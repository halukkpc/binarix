import 'package:flutter/services.dart';

/// Binarix dokunsal geri bildirim yöneticisi.
///
/// [AudioService] ile aynı singleton deseni — [setEnabled] ile Ayarlar >
/// Dokunsal Geri Bildirim tercihine bağlanır. Devre dışıyken tüm metodlar
/// no-op'tur.
class HapticService {
  HapticService._internal();
  static final HapticService instance = HapticService._internal();

  bool _enabled = true;

  void setEnabled(bool enabled) => _enabled = enabled;

  /// Seçim/dokunma geri bildirimi — chip, sekme, buton tıklamaları.
  void selectionClick() {
    if (_enabled) HapticFeedback.selectionClick();
  }

  /// Hafif vuruş — başarı/onay niteliğindeki aksiyonlar.
  void lightImpact() {
    if (_enabled) HapticFeedback.lightImpact();
  }

  /// Orta vuruş — kilitli/engellenmiş aksiyon uyarısı.
  void mediumImpact() {
    if (_enabled) HapticFeedback.mediumImpact();
  }
}
