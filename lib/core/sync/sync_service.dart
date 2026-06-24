import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:binarix/core/theme/background_palette.dart';

/// Firestore ve yerel veri arasında senkronizasyon yapar.
///
/// Strateji:
/// - Başarım sayaçları: max(local, cloud) kazanır
/// - Unlocked başarımlar: union (ikisinde de olanlar + sadece birinde olanlar)
/// - Best time: min(local, cloud)
/// - Settings: son-yazan kazanır (updatedAt epoch-ms karşılaştırması)
/// - Scores: createdAt bazlı dedup ile eksikler eklenir
class SyncService {
  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;
  final Database _db;

  const SyncService({
    required FirebaseFirestore firestore,
    required SharedPreferences prefs,
    required Database db,
  })  : _firestore = firestore,
        _prefs = prefs,
        _db = db;

  // ── Genel senkronizasyon ──────────────────────────────

  Future<void> sync(String uid) async {
    await downloadAndMerge(uid);
    await uploadAll(uid);
  }

  // ── Upload ────────────────────────────────────────────

  Future<void> uploadAll(String uid) async {
    final ref = _firestore.collection('users').doc(uid);
    await Future.wait([
      ref.collection('data').doc('achievements').set(_buildAchievementsMap()),
      ref.collection('data').doc('settings').set(_buildSettingsMap()),
      _uploadScores(uid),
    ]);
  }

  Map<String, dynamic> _buildAchievementsMap() {
    final difficulties = ['easy', 'medium', 'hard', 'expert'];
    final sizes = [4, 6, 8, 10, 12, 14];

    // Kilit açık başarımların ID listesi
    final allKeys = _prefs.getKeys();
    final unlockedIds = allKeys
        .where((k) => k.startsWith('unlocked_achievement_'))
        .where((k) => _prefs.getBool(k) == true)
        .map((k) => int.tryParse(k.replaceFirst('unlocked_achievement_', '')))
        .whereType<int>()
        .toList()
      ..sort();

    return {
      'unlocked': unlockedIds,
      'totalSolved': _prefs.getInt('ach_total_solved') ?? 0,
      'currentStreak': _prefs.getInt('ach_streak') ?? 0,
      'lastDate': _prefs.getString('ach_last_date') ?? '',
      'perfectStreak': _prefs.getInt('ach_perfect_streak') ?? 0,
      'hintlessStreak': _prefs.getInt('ach_hintless_streak') ?? 0,
      'todayCount': _prefs.getInt('ach_today_count') ?? 0,
      'todayDate': _prefs.getString('ach_today_date') ?? '',
      'hourCount': _prefs.getInt('ach_hour_count') ?? 0,
      'hourStart': _prefs.getInt('ach_hour_start') ?? 0,
      'plusSolved': _prefs.getInt('ach_plus_solved') ?? 0,
      'resetCount': _prefs.getInt('ach_reset_count') ?? 0,
      for (final d in difficulties) 'diff_$d': _prefs.getInt('ach_diff_$d') ?? 0,
      for (final s in sizes) 'bestTime_$s': _prefs.getInt('ach_best_time_$s') ?? 0,
      for (final s in sizes) 'sizeCount_$s': _prefs.getInt('ach_size_count_$s') ?? 0,
      for (final s in sizes) 'recordBroken_$s': _prefs.getInt('ach_record_broken_$s') ?? 0,
      for (final d in difficulties) 'plusDiff_$d': _prefs.getBool('ach_plus_diff_$d') ?? false,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> _buildSettingsMap() => {
        'soundEnabled':   _prefs.getBool('settings_sound')        ?? true,
        'hapticEnabled':  _prefs.getBool('settings_haptic')       ?? true,
        'themeMode':      _prefs.getInt('settings_theme')         ?? 0, // ThemeMode.system
        'locale':         _prefs.getString('settings_locale')     ?? 'tr',
        'colorBlindMode': _prefs.getBool('settings_color_blind')  ?? false,
        'showTimer':      _prefs.getBool('settings_show_timer')   ?? true,
        'backgroundPalette':
            _prefs.getInt('settings_background_palette') ?? BackgroundPalette.vanillaCloud.index,
        // Son-yazan-kazanır karşılaştırması için yerel epoch-ms.
        // serverTimestamp ile karıştırılmaz (ikisi kıyaslanamaz).
        'updatedAt':      _prefs.getInt('settings_updated_at')    ?? 0,
      };

  Future<void> _uploadScores(String uid) async {
    final rows = await _db.query('scores', orderBy: 'created_at ASC');
    if (rows.isEmpty) return;

    final scoresRef =
        _firestore.collection('users').doc(uid).collection('scores');

    // Batch yazma (max 500 doc/batch — skorlar için yeterli)
    final batch = _firestore.batch();
    for (final row in rows) {
      final docId = 'score_${row['created_at']}';
      batch.set(
        scoresRef.doc(docId),
        {
          'gridSize': row['grid_size'],
          'difficulty': row['difficulty'],
          'duration': row['duration'],
          'score': row['score'],
          'stars': row['stars'],
          'createdAt': row['created_at'],
        },
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  // ── Download & Merge ──────────────────────────────────

  Future<void> downloadAndMerge(String uid) async {
    final ref = _firestore.collection('users').doc(uid).collection('data');

    final results = await Future.wait([
      ref.doc('achievements').get(),
      ref.doc('settings').get(),
    ]);

    final achievementsDoc = results[0];
    final settingsDoc = results[1];

    if (achievementsDoc.exists) await _mergeAchievements(achievementsDoc.data()!);
    if (settingsDoc.exists) await _mergeSettings(settingsDoc.data()!);

    await _downloadScores(uid);
  }

  Future<void> _mergeAchievements(Map<String, dynamic> cloud) async {
    final difficulties = ['easy', 'medium', 'hard', 'expert'];
    final sizes = [4, 6, 8, 10, 12, 14];

    // Unlocked başarımlar — union
    final cloudUnlocked = ((cloud['unlocked'] as List?) ?? []).cast<int>();
    for (final id in cloudUnlocked) {
      await _prefs.setBool('unlocked_achievement_$id', true);
    }

    // Numerik sayaçlar — max
    await _mergeInt('ach_total_solved', cloud['totalSolved']);
    await _mergeInt('ach_streak', cloud['currentStreak']);
    await _mergeInt('ach_perfect_streak', cloud['perfectStreak']);
    await _mergeInt('ach_hintless_streak', cloud['hintlessStreak']);
    await _mergeInt('ach_today_count', cloud['todayCount']);
    await _mergeInt('ach_hour_count', cloud['hourCount']);
    await _mergeInt('ach_plus_solved', cloud['plusSolved']);
    await _mergeInt('ach_reset_count', cloud['resetCount']);

    // Tarih / string — cloud'u kullan (güncel)
    if ((cloud['lastDate'] as String?)?.isNotEmpty == true) {
      await _prefs.setString('ach_last_date', cloud['lastDate'] as String);
    }

    for (final d in difficulties) {
      await _mergeInt('ach_diff_$d', cloud['diff_$d']);
      final plusDiff = cloud['plusDiff_$d'] as bool?;
      if (plusDiff == true) await _prefs.setBool('ach_plus_diff_$d', true);
    }

    for (final s in sizes) {
      await _mergeInt('ach_size_count_$s', cloud['sizeCount_$s']);
      await _mergeInt('ach_record_broken_$s', cloud['recordBroken_$s']);

      // Best time: min (daha düşük = daha iyi)
      final localBest = _prefs.getInt('ach_best_time_$s');
      final cloudBest = cloud['bestTime_$s'] as int?;
      if (cloudBest != null && cloudBest > 0) {
        if (localBest == null || cloudBest < localBest) {
          await _prefs.setInt('ach_best_time_$s', cloudBest);
        }
      }
    }
  }

  Future<void> _mergeSettings(Map<String, dynamic> cloud) async {
    // Son-yazan kazanır: bulut yalnızca yerelden daha yeniyse uygulanır.
    // Eski kayıtlarda updatedAt serverTimestamp olabilir (int değil) → 0 say,
    // böylece yerel korunur ve sonraki uploadAll int olarak yeniden yazar.
    final cloudUpdated = cloud['updatedAt'] is int ? cloud['updatedAt'] as int : 0;
    final localUpdated = _prefs.getInt('settings_updated_at') ?? 0;
    if (cloudUpdated <= localUpdated) return;

    if (cloud['soundEnabled'] is bool) {
      await _prefs.setBool('settings_sound', cloud['soundEnabled'] as bool);
    }
    if (cloud['hapticEnabled'] is bool) {
      await _prefs.setBool('settings_haptic', cloud['hapticEnabled'] as bool);
    }
    if (cloud['themeMode'] is int) {
      await _prefs.setInt('settings_theme', cloud['themeMode'] as int);
    }
    if (cloud['locale'] is String) {
      await _prefs.setString('settings_locale', cloud['locale'] as String);
    }
    if (cloud['colorBlindMode'] is bool) {
      await _prefs.setBool('settings_color_blind', cloud['colorBlindMode'] as bool);
    }
    if (cloud['showTimer'] is bool) {
      await _prefs.setBool('settings_show_timer', cloud['showTimer'] as bool);
    }
    if (cloud['backgroundPalette'] is int) {
      await _prefs.setInt('settings_background_palette', cloud['backgroundPalette'] as int);
    }
    await _prefs.setInt('settings_updated_at', cloudUpdated);
  }

  Future<void> _downloadScores(String uid) async {
    final scoresSnap = await _firestore
        .collection('users')
        .doc(uid)
        .collection('scores')
        .get();

    if (scoresSnap.docs.isEmpty) return;

    // Mevcut local createdAt değerlerini al (dedup için)
    final localRows = await _db.query('scores', columns: ['created_at']);
    final localTimestamps =
        localRows.map((r) => r['created_at'] as int).toSet();

    final batch = <Map<String, dynamic>>[];
    for (final doc in scoresSnap.docs) {
      final data = doc.data();
      final createdAt = data['createdAt'] as int?;
      if (createdAt != null && !localTimestamps.contains(createdAt)) {
        batch.add({
          'grid_size': data['gridSize'],
          'difficulty': data['difficulty'],
          'duration': data['duration'],
          'score': data['score'],
          'stars': data['stars'] ?? 0,
          'created_at': createdAt,
        });
      }
    }

    for (final row in batch) {
      await _db.insert('scores', row,
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  // ── Yardımcı ─────────────────────────────────────────

  Future<void> _mergeInt(String key, dynamic cloudValue) async {
    final cloud = cloudValue as int?;
    if (cloud == null) return;
    final local = _prefs.getInt(key) ?? 0;
    if (cloud > local) await _prefs.setInt(key, cloud);
  }
}
