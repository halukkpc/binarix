import 'package:shared_preferences/shared_preferences.dart';

/// Streak milestone gibi ödüllerden kazanılan bonus ipucu kredilerini
/// tutar. Oyun başına ücretsiz 3 ipucu hakkı tükendiğinde ödüllü reklam
/// izlemek yerine bu bakiyeden bir kredi düşülerek ipucu kullanılabilir.
class HintWalletService {
  static const _keyBalance = 'bonus_hint_credits';

  final SharedPreferences _prefs;

  HintWalletService(this._prefs);

  int get balance => _prefs.getInt(_keyBalance) ?? 0;

  Future<void> addCredits(int amount) async {
    await _prefs.setInt(_keyBalance, balance + amount);
  }

  /// Bakiyeden bir kredi düşer. Bakiye 0'sa düşmez ve false döner.
  Future<bool> consumeCredit() async {
    final current = balance;
    if (current <= 0) return false;
    await _prefs.setInt(_keyBalance, current - 1);
    return true;
  }
}
