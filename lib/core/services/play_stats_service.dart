import 'package:shared_preferences/shared_preferences.dart';

/// Oyun sonu sayaçları: hatasız oranı ve haftalık hedef.
class PlayStatsService {
  static const keyRatedGames   = 'stats_rated_games';   // hatasız oran paydası
  static const keyPerfectGames = 'stats_perfect_games'; // hatasız çözülenler
  static const _keyWeeklyCount = 'weekly_count';
  static const _keyWeeklyStart = 'weekly_start';        // haftanın Pazartesi tarihi
  static const weeklyGoal      = 7;

  final SharedPreferences _prefs;

  // Gece yarısı race önlemi: aynı oturumda son artırılan haftalık sayaç.
  int? _sessionWeekCount;
  String? _sessionWeekStart;

  PlayStatsService(this._prefs);

  int get ratedGames  => _prefs.getInt(keyRatedGames) ?? 0;
  int get perfectGames => _prefs.getInt(keyPerfectGames) ?? 0;

  /// Her bulmaca tamamlandığında çağrılır.
  Future<void> recordGame({required int errorCount}) async {
    await _prefs.setInt(keyRatedGames, ratedGames + 1);
    if (errorCount == 0) {
      await _prefs.setInt(keyPerfectGames, perfectGames + 1);
    }

    await _incrementWeeklyCount(DateTime.now());
  }

  /// Bu haftanın hedef ilerlemesi.
  ({int goal, int count}) get weeklyProgress {
    final weekStart = _weekStart(DateTime.now());
    if (_sessionWeekCount != null && _sessionWeekStart == weekStart) {
      return (goal: weeklyGoal, count: _sessionWeekCount!);
    }
    final savedStart = _prefs.getString(_keyWeeklyStart) ?? '';
    final count = savedStart == weekStart ? (_prefs.getInt(_keyWeeklyCount) ?? 0) : 0;
    return (goal: weeklyGoal, count: count);
  }

  Future<void> _incrementWeeklyCount(DateTime now) async {
    final weekStart  = _weekStart(now);
    final savedStart = _prefs.getString(_keyWeeklyStart) ?? '';
    var count = 0;
    if (savedStart == weekStart) {
      count = _prefs.getInt(_keyWeeklyCount) ?? 0;
    } else {
      await _prefs.setString(_keyWeeklyStart, weekStart);
    }
    final newCount = count + 1;
    await _prefs.setInt(_keyWeeklyCount, newCount);
    _sessionWeekCount = newCount;
    _sessionWeekStart = weekStart;
  }

  /// Haftanın Pazartesi günü, "YYYY-MM-DD".
  static String _weekStart(DateTime date) {
    final monday = date.subtract(Duration(days: date.weekday - 1));
    final m = monday.month.toString().padLeft(2, '0');
    final d = monday.day.toString().padLeft(2, '0');
    return '${monday.year}-$m-$d';
  }
}
