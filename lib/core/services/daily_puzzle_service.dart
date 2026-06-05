import 'package:shared_preferences/shared_preferences.dart';

/// Günlük bulmaca durumunu yönetir.
///
/// - Bugünün seed'i tarih bazlı deterministik → herkes aynı bulmacayı görür.
/// - Tamamlanma durumu `daily_completed_date` anahtarıyla saklanır.
/// - Aktif oturum `daily_active_session` + `daily_active_seed` ile izlenir.
class DailyPuzzleService {
  static const _keyCompletedDate = 'daily_completed_date';
  static const _keyActiveSession = 'daily_active_session';
  static const _keyActiveSeed   = 'daily_active_seed';

  final SharedPreferences _prefs;

  DailyPuzzleService(this._prefs);

  // ── Seed ──────────────────────────────────────────────

  /// Bugünkü günlük bulmaca için deterministik seed.
  /// Formül: yıl×10000 + ay×100 + gün  (örn. 20260605)
  int get todaySeed {
    final now = DateTime.now();
    return now.year * 10000 + now.month * 100 + now.day;
  }

  // ── Aktif oturum ──────────────────────────────────────

  /// Kullanıcı günlük bulmacayı başlatırken çağrılır.
  /// Seed kaydedilir → gece yarısı edge case ve resume modu için.
  Future<void> saveActiveDailySession(int seed) async {
    await _prefs.setInt(_keyActiveSeed, seed);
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

  /// Aktif oturum bayrağını temizler.
  /// Tamamlanma, terk etme veya hata durumunda çağrılır.
  Future<void> clearActiveDailySession() async {
    await _prefs.remove(_keyActiveSeed);
    await _prefs.remove(_keyActiveSession);
  }

  // ── Tamamlanma ────────────────────────────────────────

  /// Bugünkü günlük bulmaca tamamlandı mı?
  bool get isCompletedToday =>
      _prefs.getString(_keyCompletedDate) == _todayString;

  /// Günlük bulmacayı tamamlandı olarak işaretle, ardından
  /// aktif oturum bayrağını temizler.
  ///
  /// Gece yarısı fix: bulmaca başlarken kaydedilen seed'den tarihi türetir.
  /// Sıra garantisi: clear, mark tamamlandıktan sonra çalışır.
  Future<void> markAndClearSession() async {
    final storedSeed = _prefs.getInt(_keyActiveSeed);
    final dateStr    = storedSeed != null
        ? _dateStringFromSeed(storedSeed)
        : _todayString;
    await _prefs.setString(_keyCompletedDate, dateStr);
    await clearActiveDailySession();
  }

  // ── Yardımcılar ───────────────────────────────────────

  /// Bugünün tarihi "YYYY-MM-DD" formatında.
  String get _todayString {
    final now = DateTime.now();
    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  /// Seed'den tarih string'i üretir (gece yarısı fix için).
  /// Seed formatı: yıl×10000 + ay×100 + gün
  String _dateStringFromSeed(int seed) {
    final year  = seed ~/ 10000;
    final month = (seed % 10000) ~/ 100;
    final day   = seed % 100;
    return '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  }
}
