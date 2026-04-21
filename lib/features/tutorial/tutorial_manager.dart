import 'package:shared_preferences/shared_preferences.dart';

/// Klasik ve Binary+ öğretici tamamlanma durumunu yönetir.
///
/// TutorialOverlay / TutorialPlusOverlay'in gösterilip gösterilmeyeceğini
/// SharedPreferences üzerinden kontrol eder; UI kodu içermez.
class TutorialManager {
  static const _keyCompleted     = 'isTutorialCompleted';
  static const _keyPlusCompleted = 'isBinaryPlusTutorialCompleted';

  // ── Kalıcılık — Klasik ────────────────────────────────

  static bool isCompleted(SharedPreferences prefs) =>
      prefs.getBool(_keyCompleted) ?? false;

  static Future<void> markCompleted(SharedPreferences prefs) =>
      prefs.setBool(_keyCompleted, true);

  // ── Kalıcılık — Binary+ ───────────────────────────────

  static bool isPlusCompleted(SharedPreferences prefs) =>
      prefs.getBool(_keyPlusCompleted) ?? false;

  static Future<void> markPlusCompleted(SharedPreferences prefs) =>
      prefs.setBool(_keyPlusCompleted, true);
}
