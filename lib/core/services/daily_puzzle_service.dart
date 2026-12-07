import 'package:shared_preferences/shared_preferences.dart';

/// Günlük bulmaca durumunu yönetir.
///
/// - Bugünün seed'i tarih bazlı deterministik → herkes aynı bulmacayı görür.
/// - Tamamlanma durumu `daily_completed_dates` setinde "YYYY-MM-DD" olarak saklanır.
/// - Aktif oturum `daily_active_session` + `daily_active_seed` ile izlenir.
/// - Bir ayın tüm günleri tamamlanıp ay sona erdiğinde `daily_earned_medals`
///   setine "YYYY-MM" eklenir (Günlük Bulmaca takvimi madalyaları).
class DailyPuzzleService {
  static const _keyCompletedDate  = 'daily_completed_date';   // legacy — tek tarih
  static const _keyCompletedDates = 'daily_completed_dates';  // Set<String> "YYYY-MM-DD"
  static const _keyEarnedMedals   = 'daily_earned_medals';    // Set<String> "YYYY-MM"
  static const _keyActiveSession  = 'daily_active_session';
  static const _keyActiveSeed     = 'daily_active_seed';
  static const _keySlotSeed       = 'daily_slot_seed';          // kayıtlı oturumun günü
  static const _keyStreakCount    = 'streak_count';            // int
  static const _keyLastPlayedDate = 'last_played_date';        // String ISO 8601

  final SharedPreferences _prefs;

  DailyPuzzleService(this._prefs);

  // ── Seed ──────────────────────────────────────────────

  /// Bugünkü günlük bulmaca için deterministik seed.
  /// Formül: yıl×10000 + ay×100 + gün  (örn. 20260605)
  int get todaySeed => seedForDate(DateTime.now());

  /// Verilen tarih için deterministik seed (arşiv/takvim bulmacaları için).
  int seedForDate(DateTime date) =>
      date.year * 10000 + date.month * 100 + date.day;

  // ── Aktif oturum ──────────────────────────────────────

  /// Kullanıcı günlük bulmacayı başlatırken çağrılır.
  /// Seed kaydedilir → gece yarısı edge case ve resume modu için.
  Future<void> saveActiveDailySession(int seed) async {
    await _prefs.setInt(_keyActiveSeed, seed);
    await _prefs.setInt(_keySlotSeed, seed);
    await _prefs.setBool(_keyActiveSession, true);
  }

  /// Resume modunda günlük bir oturum aktif mi?
  ///
  /// Tarih doğrulaması da yapar: eski günlerden kalan veya
  /// crash/force-quit sonrası takılıp kalan bayrakları reddeder.
  bool get hasActiveDailySession {
    if (!(_prefs.getBool(_keyActiveSession) ?? false)) return false;
    final storedSeed = _prefs.getInt(_keyActiveSeed);
    if (storedSeed == null) return false;
    // Saklanan seed BUGÜNE ait mi? Değilse bayrak stale'dir.
    return _dateStringFromSeed(storedSeed) == _todayString;
  }

  /// Kayıtlı (yarım kalmış) günlük oturumun seed'i.
  ///
  /// Aktif oturum bayrağından farklı olarak oyun ekranından çıkınca
  /// silinmez; yalnızca başka bir gün başlatılınca ya da bulmaca
  /// tamamlanınca değişir. Ana sayfadaki "Devam Et" buna bakar.
  int? get savedSessionSeed => _prefs.getInt(_keySlotSeed);

  /// Kayıtlı günlük oturum bugünün bulmacasına mı ait?
  bool get isTodaySessionSaved =>
      savedSessionSeed == todaySeed && !isCompletedToday;

  /// Devam eden günlük bulmacanın tarihi (arşivden oynananlar dahil).
  DateTime? get activeDailyDate {
    final seed = _prefs.getInt(_keyActiveSeed);
    if (seed == null) return null;
    return DateTime(seed ~/ 10000, (seed % 10000) ~/ 100, seed % 100);
  }

  /// Aktif oturum bayrağını temizler.
  /// Tamamlanma, terk etme veya hata durumunda çağrılır.
  Future<void> clearActiveDailySession() async {
    await _prefs.remove(_keyActiveSeed);
    await _prefs.remove(_keyActiveSession);
  }

  // ── Tamamlanma ────────────────────────────────────────

  /// Bugünkü günlük bulmaca tamamlandı mı?
  bool get isCompletedToday => _completedDates.contains(_todayString);

  /// Verilen tarihin günlük bulmacası tamamlandı mı? (takvim için)
  bool isCompletedOn(DateTime date) =>
      _completedDates.contains(_dateString(date));

  /// Güncel streak sayısı — `streak_count`'tan okunur. Bu anahtar henüz
  /// yoksa (eski sürümden güncellenen kullanıcı), `daily_completed_dates`
  /// setinden bir kerelik geriye dönük hesaplanır; ilk [recordStreak]
  /// çağrısında kalıcı hale gelir.
  int get currentStreak => _prefs.getInt(_keyStreakCount) ?? _legacyComputedStreak;

  /// Saklanan streak hâlâ pozitifken kullanıcı dünden önce (2+ gün) hiç
  /// oynamadıysa true — fiilen kırılmış ama henüz sıfırlanmamış demektir.
  /// Asıl sıfırlama yalnızca bir sonraki [recordStreak] çağrısında olur;
  /// bu getter o ana kadar bildirim metnini doğru göstermek için kullanılır.
  bool get isStreakBroken {
    final stored = _prefs.getInt(_keyStreakCount) ?? 0;
    if (stored == 0) return false;
    final lastStr = _prefs.getString(_keyLastPlayedDate);
    if (lastStr == null) return false;
    final today = _dateOnly(DateTime.now());
    final lastDay = _dateOnly(DateTime.parse(lastStr));
    return lastDay.isBefore(today.subtract(const Duration(days: 1)));
  }

  /// Eski sürümlerde streak, tamamlanan tarihler setinden taranarak
  /// hesaplanıyordu. Yalnızca migration için kullanılır.
  int get _legacyComputedStreak {
    final dates = _completedDates;
    if (dates.isEmpty) return 0;

    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    if (!dates.contains(_dateString(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    int streak = 0;
    while (dates.contains(_dateString(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Streak'i güncelle: son oynama tarihi bugünse değişmez, dünse +1,
  /// daha eskiyse (veya ilk kezse) 1'e sıfırlanır (bugün sayılır).
  /// Önceki ve yeni streak değerini döndürür — milestone tespiti için.
  Future<({int previous, int current})> recordStreak() async {
    final previous = currentStreak;
    final now      = DateTime.now();
    final today    = DateTime(now.year, now.month, now.day);
    final lastStr  = _prefs.getString(_keyLastPlayedDate);
    final lastDay  = lastStr != null ? _dateOnly(DateTime.parse(lastStr)) : null;

    int current;
    if (lastDay == today) {
      current = previous;
    } else if (lastDay == today.subtract(const Duration(days: 1))) {
      current = previous + 1;
    } else {
      current = 1;
    }

    await _prefs.setInt(_keyStreakCount, current);
    await _prefs.setString(_keyLastPlayedDate, today.toIso8601String());
    return (previous: previous, current: current);
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Günlük bulmacayı tamamlandı olarak işaretle, streak'i güncelle,
  /// ardından aktif oturum bayrağını temizler.
  ///
  /// Gece yarısı fix: bulmaca başlarken kaydedilen seed'den tarihi türetir.
  /// Bu, arşivden oynanan geçmiş günler için de doğru tarihi işaretler.
  /// Sıra garantisi: clear, mark tamamlandıktan sonra çalışır.
  Future<({int previous, int current})> markAndClearSession() async {
    final storedSeed = _prefs.getInt(_keyActiveSeed);
    final dateStr    = storedSeed != null
        ? _dateStringFromSeed(storedSeed)
        : _todayString;

    final dates = _completedDates;
    if (dates.add(dateStr)) {
      await _prefs.setStringList(_keyCompletedDates, dates.toList());
    }

    final parts = dateStr.split('-');
    await _checkAndAwardMedal(int.parse(parts[0]), int.parse(parts[1]));

    final streakResult = await recordStreak();
    if (_prefs.getInt(_keySlotSeed) == storedSeed) await _prefs.remove(_keySlotSeed);
    await clearActiveDailySession();
    return streakResult;
  }

  // ── Takvim & İlerleme ─────────────────────────────────

  /// Verilen ay için tamamlanan gün sayısı ve ayın toplam gün sayısı.
  /// `month` 1-12 aralığında.
  ({int completed, int total}) monthProgress(int year, int month) {
    final total = DateTime(year, month + 1, 0).day;
    final completed = _completedDates.where((d) {
      final p = d.split('-');
      return p.length == 3 &&
          int.tryParse(p[0]) == year &&
          int.tryParse(p[1]) == month;
    }).length;
    return (completed: completed, total: total);
  }

  /// Tamamlanan günlük bulmacalardaki en uzun ardışık gün dizisi.
  int get longestStreak {
    final days = _completedDates
        .map(DateTime.tryParse)
        .whereType<DateTime>()
        .map((d) => DateTime.utc(d.year, d.month, d.day))
        .toSet()
        .toList()
      ..sort();
    var best = 0, run = 0;
    DateTime? prev;
    for (final d in days) {
      run = (prev != null && d.difference(prev).inDays == 1) ? run + 1 : 1;
      if (run > best) best = run;
      prev = d;
    }
    return best > currentStreak ? best : currentStreak;
  }

  // ── Madalyalar ────────────────────────────────────────

  /// Madalya kazanılan aylar, "YYYY-MM" formatında.
  Set<String> get earnedMedals =>
      (_prefs.getStringList(_keyEarnedMedals) ?? const []).toSet();

  /// Verilen ayın madalyası kazanıldı mı?
  bool isMedalEarned(int year, int month) =>
      earnedMedals.contains(_monthKey(year, month));

  /// Ayın tüm günleri tamamlandıysa ve ay sona erdiyse madalya ver.
  Future<void> _checkAndAwardMedal(int year, int month) async {
    final progress = monthProgress(year, month);
    if (progress.completed < progress.total) return;

    final monthEnd = DateTime(year, month + 1, 0);
    final now      = DateTime.now();
    final today    = DateTime(now.year, now.month, now.day);
    if (monthEnd.isAfter(today)) return; // ay henüz bitmedi

    final key    = _monthKey(year, month);
    final medals = earnedMedals;
    if (medals.add(key)) {
      await _prefs.setStringList(_keyEarnedMedals, medals.toList());
    }
  }

  /// Geçmiş (sona ermiş) tüm tam-dolu ayların madalyalarını geriye dönük verir.
  ///
  /// [_checkAndAwardMedal] yalnızca bir günlük tamamlandığında çağrıldığından,
  /// bir ay tamamen doldurulup ay bittikten sonra hiç günlük oynanmazsa madalya
  /// verilmeden kalabilir. Bu metot takvim açılışında o boşluğu kapatır;
  /// guard'lar sayesinde idempotenttir.
  Future<void> reconcileMedals() async {
    final months = <String>{};
    for (final d in _completedDates) {
      final p = d.split('-');
      if (p.length == 3) months.add('${p[0]}-${p[1]}');
    }
    for (final m in months) {
      final p = m.split('-');
      await _checkAndAwardMedal(int.parse(p[0]), int.parse(p[1]));
    }
  }

  // ── Yardımcılar ───────────────────────────────────────

  /// Tüm tamamlanan tarihler ("YYYY-MM-DD"). Eski tek-tarih anahtarı
  /// (varsa) sete dahil edilir — ayrı bir migration adımına gerek kalmaz.
  Set<String> get _completedDates {
    final dates  = (_prefs.getStringList(_keyCompletedDates) ?? const []).toSet();
    final legacy = _prefs.getString(_keyCompletedDate);
    if (legacy != null) dates.add(legacy);
    return dates;
  }

  /// Bugünün tarihi "YYYY-MM-DD" formatında.
  String get _todayString => _dateString(DateTime.now());

  String _dateString(DateTime date) =>
      '${date.year}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _monthKey(int year, int month) =>
      '$year-${month.toString().padLeft(2, '0')}';

  /// Seed'den tarih string'i üretir (gece yarısı fix için).
  /// Seed formatı: yıl×10000 + ay×100 + gün
  String _dateStringFromSeed(int seed) {
    final year  = seed ~/ 10000;
    final month = (seed % 10000) ~/ 100;
    final day   = seed % 100;
    return _dateString(DateTime(year, month, day));
  }
}
