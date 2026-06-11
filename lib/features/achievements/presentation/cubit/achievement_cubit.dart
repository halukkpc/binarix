import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/achievements/domain/entities/achievement.dart';
import 'package:binarix/features/achievements/domain/entities/achievement_definitions.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_state.dart';

class AchievementCubit extends Cubit<AchievementState> {
  final SharedPreferences _prefs;

  // ── SharedPreferences anahtarları ─────────────────────
  static const _pfx                = 'unlocked_achievement_';
  static const _keyTotal            = 'ach_total_solved';
  static const _keyStreak           = 'ach_streak';
  static const _keyLastDate         = 'ach_last_date';
  static const _keyPerfectStreak    = 'ach_perfect_streak';       // hatasız seri
  static const _keyHintlessStreak   = 'ach_hintless_streak';      // ipuçsuz seri
  static const _keyTodayCount       = 'ach_today_count';
  static const _keyTodayDate        = 'ach_today_date';
  static const _keyHourCount        = 'ach_hour_count';
  static const _keyHourStart        = 'ach_hour_start';
  static const _keyPlusSolved       = 'ach_plus_solved';
  static const _keyResetCount       = 'ach_reset_count';
  // Her zorluk için çözüm sayısı
  static String _diffKey(TakuzuDifficulty d) => 'ach_diff_${d.name}';
  // Her grid boyutu için en iyi süre (saniye)
  static String _bestTimeKey(int size)        => 'ach_best_time_$size';
  // Her grid boyutu için tamamlama sayısı
  static String _sizeCountKey(int size)       => 'ach_size_count_$size';
  // Her boyutta kaç kez rekor kırıldı
  static String _recordBrokenKey(int size)    => 'ach_record_broken_$size';
  // Binary+ tüm zorlukları tamamlama
  static String _plusDiffKey(TakuzuDifficulty d) => 'ach_plus_diff_${d.name}';
  // Boyut+zorluk kombinasyonu sayacı (Özellik 2)
  static String _comboCountKey(int size, TakuzuDifficulty d) => 'ach_count_${size}_${d.name}';
  // Boyut+zorluk kombinasyonu en iyi süresi (Özellik 3)
  static String _comboBestKey(int size, TakuzuDifficulty d)  => 'ach_best_${size}_${d.name}';
  // Haftalık hedef (Özellik 6)
  // Haftayı hafta numarası+yıl yerine Pazartesi tarihi ("YYYY-MM-DD") ile
  // tanımlıyoruz — Aralık sonu ISO-hafta tutarsızlığını önler.
  static const _keyWeeklyCount = 'weekly_count';
  static const _keyWeeklyStart = 'weekly_start'; // o haftanın Pazartesi tarihi

  // Gece yarısı race önlemi: aynı oturumda son artırılan haftalık sayacı
  // bellekte tutar; weeklyProgress bunu SharedPrefs'e gitmeden önce okur.
  int? _sessionWeekCount;

  AchievementCubit(this._prefs)
      : super(const AchievementState(achievements: [])) {
    _load();
  }

  // ── Yükleme ───────────────────────────────────────────

  void _load() {
    final loaded = AchievementDefinitions.all.map((a) {
      final unlocked = _prefs.getBool('$_pfx${a.id}') ?? false;
      return a.copyWith(isUnlocked: unlocked);
    }).toList();
    emit(AchievementState(achievements: loaded));
  }

  // ── Oyun sonu kontrol ─────────────────────────────────

  /// Her bulmaca tamamlandığında çağrılır.
  /// Yeni açılan başarımları ve yeni açılan grid boyutlarını döndürür (toast için).
  Future<({List<Achievement> achievements, List<int> unlockedGridSizes})> checkAfterGame({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
    required Duration         elapsed,
    required int              hintsUsed,
    required int              errorCount,
    required int              undoCount,
    required GameMode         gameMode,
  }) async {
    final now      = DateTime.now();
    final seconds  = elapsed.inSeconds;
    final isPlus   = gameMode == GameMode.plus;

    // ── İstatistikleri güncelle ───────────────────────
    final oldTotal = _prefs.getInt(_keyTotal) ?? 0;
    final total    = oldTotal + 1;
    await _prefs.setInt(_keyTotal, total);

    // Günlük sayaç
    final todayStr   = '${now.year}-${now.month}-${now.day}';
    final savedToday = _prefs.getString(_keyTodayDate) ?? '';
    int todayCount   = savedToday == todayStr ? (_prefs.getInt(_keyTodayCount) ?? 0) : 0;
    todayCount++;
    await _prefs.setString(_keyTodayDate, todayStr);
    await _prefs.setInt(_keyTodayCount, todayCount);

    // Saatlik sayaç
    final nowMs    = now.millisecondsSinceEpoch;
    final hourStartMs = _prefs.getInt(_keyHourStart) ?? 0;
    int hourCount = (nowMs - hourStartMs < 3600000)
        ? (_prefs.getInt(_keyHourCount) ?? 0)
        : 0;
    if (hourCount == 0) await _prefs.setInt(_keyHourStart, nowMs);
    hourCount++;
    await _prefs.setInt(_keyHourCount, hourCount);

    // Gün serisi (streak)
    final lastDateStr = _prefs.getString(_keyLastDate) ?? '';
    final yesterday   = DateTime(now.year, now.month, now.day - 1);
    final lastDate    = lastDateStr.isEmpty
        ? null
        : DateTime.tryParse(lastDateStr);
    int streak = _prefs.getInt(_keyStreak) ?? 0;
    if (lastDate == null || lastDate.isBefore(yesterday)) {
      streak = 1;
    } else if (lastDate.day == yesterday.day &&
        lastDate.month == yesterday.month &&
        lastDate.year == yesterday.year) {
      streak++;
    }
    await _prefs.setInt(_keyStreak, streak);
    await _prefs.setString(_keyLastDate, todayStr);

    // Hatasız seri
    int perfStreak = _prefs.getInt(_keyPerfectStreak) ?? 0;
    perfStreak = errorCount == 0 ? perfStreak + 1 : 0;
    await _prefs.setInt(_keyPerfectStreak, perfStreak);

    // İpuçsuz seri
    int hintlessStreak = _prefs.getInt(_keyHintlessStreak) ?? 0;
    hintlessStreak = hintsUsed == 0 ? hintlessStreak + 1 : 0;
    await _prefs.setInt(_keyHintlessStreak, hintlessStreak);

    // Zorluk sayacı
    final diffCount = (_prefs.getInt(_diffKey(difficulty)) ?? 0) + 1;
    await _prefs.setInt(_diffKey(difficulty), diffCount);

    // Grid boyutu sayacı
    final sizeCount = (_prefs.getInt(_sizeCountKey(gridSize)) ?? 0) + 1;
    await _prefs.setInt(_sizeCountKey(gridSize), sizeCount);

    // En iyi süre / rekor
    final bestKey  = _bestTimeKey(gridSize);
    final prevBest = _prefs.getInt(bestKey);
    int recordBroken = _prefs.getInt(_recordBrokenKey(gridSize)) ?? 0;
    if (prevBest == null || seconds < prevBest) {
      await _prefs.setInt(bestKey, seconds);
      if (prevBest != null) {
        recordBroken++;
        await _prefs.setInt(_recordBrokenKey(gridSize), recordBroken);
      }
    }

    // Boyut+zorluk kombo sayacı (Özellik 2)
    final comboCount = (_prefs.getInt(_comboCountKey(gridSize, difficulty)) ?? 0) + 1;
    await _prefs.setInt(_comboCountKey(gridSize, difficulty), comboCount);

    // Boyut+zorluk kombo en iyi süresi (Özellik 3)
    final comboBestKey  = _comboBestKey(gridSize, difficulty);
    final prevComboBest = _prefs.getInt(comboBestKey);
    if (prevComboBest == null || seconds < prevComboBest) {
      await _prefs.setInt(comboBestKey, seconds);
    }

    // Haftalık sayaç (Özellik 6)
    await _incrementWeeklyCount(now);

    // Binary+ sayacı ve zorluk takibi
    if (isPlus) {
      final plus = (_prefs.getInt(_keyPlusSolved) ?? 0) + 1;
      await _prefs.setInt(_keyPlusSolved, plus);
      await _prefs.setBool(_plusDiffKey(difficulty), true);
    }

    // ── Koşul kontrolleri ────────────────────────────
    final toUnlock = <int>[];

    // Temel (1-10)
    if (total >= 1)   toUnlock.add(1);
    if (gridSize == 4)  toUnlock.add(2);
    if (gridSize == 6)  toUnlock.add(3);
    if (gridSize == 8)  toUnlock.add(4);
    if (gridSize == 10) toUnlock.add(5);
    if (gridSize == 12) toUnlock.add(6);
    if (gridSize == 14) toUnlock.add(7);
    if (_allSizesCompleted()) toUnlock.add(8);
    if (_allDifficultiesTried()) toUnlock.add(9);
    if (total >= 3)   toUnlock.add(10);

    // Mükemmellik (11-20)
    if (errorCount == 0)                                   toUnlock.add(11);
    if (hintsUsed == 0)                                    toUnlock.add(12);
    if (gridSize == 10 && errorCount == 0 && hintsUsed == 0) toUnlock.add(13);
    if (perfStreak >= 5)                                   toUnlock.add(14);
    if (undoCount == 0)                                    toUnlock.add(15);
    if (difficulty == TakuzuDifficulty.expert &&
        errorCount == 0 && hintsUsed == 0) {
      toUnlock.add(16);
    }
    if (perfStreak >= 10)                                  toUnlock.add(17);
    if (_weekWithoutErrors())                              toUnlock.add(18);
    if (hintlessStreak >= 25)                              toUnlock.add(19);
    if (gridSize == 14 && difficulty == TakuzuDifficulty.expert &&
        errorCount == 0 && hintsUsed == 0) {
      toUnlock.add(20);
    }

    // Hız (21-30)
    if (gridSize == 4  && seconds <= 30)                   toUnlock.add(21);
    if (gridSize == 6  && seconds <= 120)                  toUnlock.add(22);
    if (gridSize == 8  && seconds <= 300)                  toUnlock.add(23);
    if (gridSize == 10 && seconds <= 600)                  toUnlock.add(24);
    if (todayCount >= 10)                                  toUnlock.add(25);
    if (hourCount >= 5)                                    toUnlock.add(26);
    if (seconds <= 300)                                    toUnlock.add(27);
    if (recordBroken >= 3)                                 toUnlock.add(28);
    if (difficulty == TakuzuDifficulty.easy && seconds <= 20) toUnlock.add(29);
    if (_allSizeRecordsSet())                              toUnlock.add(30);

    // Miktar (31-40)
    if (total >= 10)   toUnlock.add(31);
    if (total >= 50)   toUnlock.add(32);
    if (total >= 100)  toUnlock.add(33);
    if (total >= 500)  toUnlock.add(34);
    if (total >= 1000) toUnlock.add(35);
    if (_allDifficultiesX10()) toUnlock.add(36);
    if (streak >= 7)   toUnlock.add(37);
    if (streak >= 30)  toUnlock.add(38);
    if (streak >= 90)  toUnlock.add(39);
    if (streak >= 14)  toUnlock.add(40);

    // Binary+ (41-50)
    final plusTotal = _prefs.getInt(_keyPlusSolved) ?? 0;
    if (isPlus && plusTotal >= 1)   toUnlock.add(41);
    if (isPlus && plusTotal >= 5)   toUnlock.add(42);
    if (isPlus && errorCount == 0)  toUnlock.add(43);
    if (isPlus && hintsUsed == 0)   toUnlock.add(44);
    if (isPlus && difficulty == TakuzuDifficulty.expert) toUnlock.add(45);
    if (isPlus && plusTotal >= 25)  toUnlock.add(46);
    if (isPlus && _allPlusDifficulties()) toUnlock.add(47);
    if (isPlus && plusTotal >= 50)  toUnlock.add(48);
    if (isPlus && difficulty == TakuzuDifficulty.expert && seconds <= 300) toUnlock.add(49);
    if (isPlus && gridSize == 10 && errorCount == 0 &&
        hintsUsed == 0 && undoCount == 0) {
      toUnlock.add(50);
    }

    // Gizli (51-60)
    final hour = now.hour;
    if (hour >= 0 && hour < 4)     toUnlock.add(51);
    if (hour < 6)                  toUnlock.add(52);
    if (seconds >= 1800)           toUnlock.add(54);
    if (now.month == 1 && now.day == 1) toUnlock.add(55);

    // 60: Tüm diğerleri açıksa
    final currentUnlocked = state.achievements
        .where((a) => a.isUnlocked)
        .map((a) => a.id)
        .toSet()
      ..addAll(toUnlock);
    if (currentUnlocked.containsAll(List.generate(59, (i) => i + 1))) {
      toUnlock.add(60);
    }

    final unlocked = await _unlock(toUnlock);
    // Yeni başarım açılmasa bile streak/haftalık ilerleme gösteren
    // ekranların (Profil, İstatistik) güncellenmesi için emit yap
    if (unlocked.isEmpty) {
      emit(state.copyWith(achievements: state.achievements));
    }

    // Grid boyutu kilidi (Özellik 6: ADIM 6)
    final unlockedGridSizes = <int>[];
    for (final entry in _gridSizeUnlockThresholds.entries) {
      if (oldTotal < entry.value && total >= entry.value) {
        unlockedGridSizes.add(entry.key);
      }
    }

    return (achievements: unlocked, unlockedGridSizes: unlockedGridSizes);
  }

  /// ARB başlık anahtarına göre başarım aç (ID kullanmadan).
  Future<void> unlockByTitleKey(String titleKey) async {
    final match = AchievementDefinitions.all
        .where((a) => a.titleKey == titleKey)
        .toList();
    if (match.isEmpty) return;
    await _unlock([match.first.id]);
  }

  /// Tahtayı sıfırlama sayacı (başarım #53).
  Future<void> recordReset() async {
    final count = (_prefs.getInt(_keyResetCount) ?? 0) + 1;
    await _prefs.setInt(_keyResetCount, count);
    if (count >= 5) await _unlock([53]);
  }

  // ── Yardımcılar ───────────────────────────────────────

  Future<List<Achievement>> _unlock(List<int> ids) async {
    if (ids.isEmpty) return [];
    final current = List<Achievement>.from(state.achievements);
    final newlyUnlocked = <Achievement>[];

    for (final id in ids) {
      final idx = current.indexWhere((a) => a.id == id);
      if (idx == -1 || current[idx].isUnlocked) continue;
      current[idx] = current[idx].copyWith(isUnlocked: true);
      await _prefs.setBool('$_pfx$id', true);
      newlyUnlocked.add(current[idx]);
    }

    if (newlyUnlocked.isNotEmpty) {
      emit(state.copyWith(
        achievements:  current,
        newlyUnlocked: newlyUnlocked,
      ));
    }
    return newlyUnlocked;
  }

  void clearNewlyUnlocked() {
    emit(state.copyWith(newlyUnlocked: []));
  }

  /// Güncel streak bilgisini döndürür (menü banner'ı için).
  ({int streak, bool playedToday}) get streakInfo {
    final streak      = _prefs.getInt(_keyStreak) ?? 0;
    final lastDateStr = _prefs.getString(_keyLastDate) ?? '';
    final now         = DateTime.now();
    final todayStr    = '${now.year}-${now.month}-${now.day}';
    return (streak: streak, playedToday: lastDateStr == todayStr);
  }

  bool _allSizesCompleted() {
    for (final size in [4, 6, 8, 10, 12, 14]) {
      if ((_prefs.getInt(_sizeCountKey(size)) ?? 0) == 0) return false;
    }
    return true;
  }

  bool _allDifficultiesTried() {
    for (final d in TakuzuDifficulty.values) {
      if ((_prefs.getInt(_diffKey(d)) ?? 0) == 0) return false;
    }
    return true;
  }

  bool _allDifficultiesX10() {
    for (final d in TakuzuDifficulty.values) {
      if ((_prefs.getInt(_diffKey(d)) ?? 0) < 10) return false;
    }
    return true;
  }

  bool _allPlusDifficulties() {
    for (final d in TakuzuDifficulty.values) {
      if (!(_prefs.getBool(_plusDiffKey(d)) ?? false)) return false;
    }
    return true;
  }

  bool _allSizeRecordsSet() {
    for (final size in [4, 6, 8, 10, 12, 14]) {
      if (_prefs.getInt(_bestTimeKey(size)) == null) return false;
    }
    return true;
  }

  bool _weekWithoutErrors() {
    // Basitleştirilmiş: 7 günlük seri + bu oyun hatasızsa
    return (_prefs.getInt(_keyStreak) ?? 0) >= 7 &&
        (_prefs.getInt(_keyPerfectStreak) ?? 0) > 0;
  }

  // ── Özellik 4: Zorluk Kilidi ──────────────────────────

  /// Verilen zorluk seviyesinin açık olup olmadığını döndürür.
  /// Easy her zaman açık; diğerleri bir önceki seviyeden 5 bulmaca gerektirir.
  bool isDifficultyUnlocked(TakuzuDifficulty d) {
    if (d == TakuzuDifficulty.easy) return true;
    final prev = TakuzuDifficulty.values[d.index - 1];
    return (_prefs.getInt(_diffKey(prev)) ?? 0) >= 5;
  }

  // ── ADIM 6: Grid Boyutu Kilidi ────────────────────────

  /// 10×10/12×12/14×14 için toplam tamamlanan bulmaca eşikleri.
  static const _gridSizeUnlockThresholds = <int, int>{10: 5, 12: 15, 14: 30};

  /// Verilen grid boyutunun açık olup olmadığını döndürür.
  /// 4/6/8 her zaman açık; 10/12/14 toplam çözülen bulmaca sayısına göre kilitlenir.
  bool isGridSizeUnlocked(int size) {
    final threshold = _gridSizeUnlockThresholds[size];
    if (threshold == null) return true;
    return (_prefs.getInt(_keyTotal) ?? 0) >= threshold;
  }

  /// Verilen grid boyutunun açılması için kalan bulmaca sayısı.
  int puzzlesUntilGridSizeUnlock(int size) {
    final threshold = _gridSizeUnlockThresholds[size];
    if (threshold == null) return 0;
    final remaining = threshold - (_prefs.getInt(_keyTotal) ?? 0);
    return remaining > 0 ? remaining : 0;
  }


  // ── Özellik 6: Haftalık Hedef ────────────────────────

  /// Haftalık hedef ilerleme bilgisi.
  ({int goal, int count}) get weeklyProgress {
    // Aynı oturumda bulmaca tamamlandıysa bellek önbelleğini kullan.
    // Bu, Pazar 23:59 → Pazartesi 00:00 geçişindeki görsel tutarsızlığı önler.
    if (_sessionWeekCount != null) {
      return (goal: 7, count: _sessionWeekCount!);
    }
    final todayStart = _weekStart(DateTime.now());
    final savedStart = _prefs.getString(_keyWeeklyStart) ?? '';
    final count = (savedStart == todayStart)
        ? (_prefs.getInt(_keyWeeklyCount) ?? 0)
        : 0;
    return (goal: 7, count: count);
  }

  Future<void> _incrementWeeklyCount(DateTime now) async {
    final weekStart = _weekStart(now);
    final savedStart = _prefs.getString(_keyWeeklyStart) ?? '';

    int count = 0;
    if (savedStart == weekStart) {
      count = _prefs.getInt(_keyWeeklyCount) ?? 0;
    } else {
      // Yeni hafta: count'u önce sıfırla, sonra hafta anahtarını yaz.
      await _prefs.setInt(_keyWeeklyCount, 0);
      await _prefs.setString(_keyWeeklyStart, weekStart);
    }
    final newCount = count + 1;
    await _prefs.setInt(_keyWeeklyCount, newCount);
    _sessionWeekCount = newCount;
  }

  /// O tarihin haftasının Pazartesi gününü "YYYY-MM-DD" olarak döndürür.
  /// Hafta numarası + yıl yerine bu kullanılır; Aralık sonu kenar durumunu
  /// (ISO 8601'in bazı günleri gelecek yılın 1. haftasına ataması) önler.
  static String _weekStart(DateTime date) {
    final monday = date.subtract(Duration(days: date.weekday - 1));
    final m = monday.month.toString().padLeft(2, '0');
    final d = monday.day.toString().padLeft(2, '0');
    return '${monday.year}-$m-$d';
  }
}
