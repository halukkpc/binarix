import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:binarix/core/services/play_stats_service.dart';

/// Firestore ve yerel veri arasında senkronizasyon yapar.
///
/// Strateji:
/// - Oyun sayaçları (hatasız oranı): max(local, cloud) kazanır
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
      ref.collection('data').doc('achievements').set(_buildCountersMap()),
      ref.collection('data').doc('settings').set(_buildSettingsMap()),
      _uploadScores(uid),
    ]);
  }

  /// Oyun sayaçları. Bulut dokümanı eski adıyla ('achievements') yazılır.
  Map<String, dynamic> _buildCountersMap() => {
        'ratedGames':   _prefs.getInt(PlayStatsService.keyRatedGames) ?? 0,
        'perfectGames': _prefs.getInt(PlayStatsService.keyPerfectGames) ?? 0,
        'updatedAt':    FieldValue.serverTimestamp(),
      };

  Map<String, dynamic> _buildSettingsMap() => {
        'soundEnabled':   _prefs.getBool('settings_sound')        ?? true,
        'hapticEnabled':  _prefs.getBool('settings_haptic')       ?? true,
        'themeMode':      _prefs.getInt('settings_theme')         ?? 0, // ThemeMode.system
        'locale':         _prefs.getString('settings_locale')     ?? 'tr',
        'colorBlindMode': _prefs.getBool('settings_color_blind')  ?? false,
        'showTimer':      _prefs.getBool('settings_show_timer')   ?? true,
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

    final countersDoc = results[0];
    final settingsDoc = results[1];

    if (countersDoc.exists) await _mergeCounters(countersDoc.data()!);
    if (settingsDoc.exists) await _mergeSettings(settingsDoc.data()!);

    await _downloadScores(uid);
  }

  Future<void> _mergeCounters(Map<String, dynamic> cloud) async {
    await _mergeInt(PlayStatsService.keyRatedGames, cloud['ratedGames']);
    await _mergeInt(PlayStatsService.keyPerfectGames, cloud['perfectGames']);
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
