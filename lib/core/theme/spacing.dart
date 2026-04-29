import 'package:flutter/material.dart';

/// 8dp grid tabanlı spacing sistemi.
///
/// Tüm değerler 8'in katlarıdır (4dp xs istisnası ile birlikte).
/// Widget'lar hardcoded sayı yerine bu sabitlerden referans alır.
abstract final class Spacing {
  // ── Spacing Tokenları ─────────────────────────────────────────────────────

  /// 4dp — ikon-metin aralığı, iç padding küçük.
  static const double xs = 4.0;

  /// 8dp — bileşen içi padding, bitişik elementler arası.
  static const double sm = 8.0;

  /// 16dp — kart padding, section içi gruplar arası.
  static const double md = 16.0;

  /// 24dp — bölümler arası, modal padding.
  static const double lg = 24.0;

  /// 32dp — ekranın kenar boşlukları.
  static const double xl = 32.0;

  /// 48dp — büyük başlık altı boşlukları.
  static const double xxl = 48.0;

  // ── Izgara Hesaplama ──────────────────────────────────────────────────────

  /// Izgara kenar boşluğu (her iki yan).
  static const double gridPadding = 16.0;

  /// Hücreler arası boşluk.
  static const double cellGap = 2.0;

  /// Responsive hücre boyutu hesaplama.
  ///
  /// [screenWidth] — kullanılabilir ekran genişliği (px)
  /// [columns]     — ızgara sütun sayısı (gridSize)
  /// [maxHeight]   — (opsiyonel) dikey taşmayı önlemek için üst sınır
  static double cellSize({
    required double screenWidth,
    required int columns,
    double? maxHeight,
  }) {
    // 4x4 gibi küçük ızgaralarda çok büyük hücre oluşumunu ve taşmayı önlemek için padding'i oranlıyoruz
    final double currentPadding = columns <= 6 ? 24.0 : gridPadding;
    final double horizontalSpace = screenWidth - (2 * currentPadding) - ((columns - 1) * cellGap);
    
    final double size = horizontalSpace / columns;

    // Hata Yakalama: Hesaplama sonucu NaN, Infinity veya geçersizse güvenli bir varsayılan (40.0) dön
    if (size.isNaN || size.isInfinite || size <= 0) return 40.0;

    // 14x14 için alt sınırı 16.0'a çekerek dar ekranlarda taşmayı önlüyoruz.
    return size.clamp(16.0, 80.0);
  }

  /// Izgara boyutuna göre minimum hücre boyutu.
  static double minCellSize(int columns) {
    if (columns <= 4)  return 44.0; // 72.0 değeri dar ekranlarda overflow'a neden oluyordu
    if (columns <= 8)  return 32.0;
    if (columns <= 10) return 28.0;
    if (columns <= 12) return 22.0; // 12×12
    return 18.0;                     // 14×14
  }

  /// Izgara boyutuna göre önerilen hücre boyutu.
  static double recommendedCellSize(int columns) {
    if (columns <= 4)  return 64.0;
    if (columns <= 8)  return 48.0;
    if (columns <= 10) return 40.0;
    if (columns <= 12) return 28.0; // 12×12
    return 24.0;                     // 14×14
  }

  // ── Border Radius Tokenları ───────────────────────────────────────────────

  /// 12dp — hücre köşeleri (yuvarlak)
  static const double radiusSm = 12.0;

  /// 16dp — buton köşeleri (daha yuvarlak)
  static const double radiusMd = 16.0;

  /// 20dp — kart köşeleri (yumuşak)
  static const double radiusLg = 20.0;

  /// 24dp — modal köşeleri (çok yuvarlak)
  static const double radiusXl = 24.0;

  // ── BorderRadius nesneleri ────────────────────────────────────────────────

  static const BorderRadius brSm = BorderRadius.all(Radius.circular(radiusSm));
  static const BorderRadius brMd = BorderRadius.all(Radius.circular(radiusMd));
  static const BorderRadius brLg = BorderRadius.all(Radius.circular(radiusLg));
  static const BorderRadius brXl = BorderRadius.all(Radius.circular(radiusXl));

  // ── EdgeInsets Yardımcıları ───────────────────────────────────────────────

  static const EdgeInsets paddingXs = EdgeInsets.all(xs);
  static const EdgeInsets paddingSm = EdgeInsets.all(sm);
  static const EdgeInsets paddingMd = EdgeInsets.all(md);
  static const EdgeInsets paddingLg = EdgeInsets.all(lg);
  static const EdgeInsets paddingXl = EdgeInsets.all(xl);

  static const EdgeInsets paddingHorizontalMd =
      EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets paddingHorizontalXl =
      EdgeInsets.symmetric(horizontal: xl);

  // ── Soft Shadow Tokenları ────────────────────────────────────────
  
  static List<BoxShadow> get softShadow => const [
        BoxShadow(
          color: Color(0x15000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get mediumShadow => const [
        BoxShadow(
          color: Color(0x20000000),
          blurRadius: 20,
          offset: Offset(0, 8),
        ),
      ];
}
