import 'package:flutter/material.dart';

/// Material Design 3 renk token'ları.
///
/// Tüm renkler sabit; tema tarafından tüketilir.
/// Widget'lar doğrudan bu sınıfı kullanmaz —
/// `Theme.of(context).colorScheme` üzerinden erişir.
abstract final class AppColors {
  // ── Seed rengi ──────────────────────────────────────────
  static const Color seed = Color(0xFF5F91B8); // Steel Blue

  // ── Light scheme ────────────────────────────────────────
  static const Color primary          = Color(0xFF5F91B8);
  static const Color onPrimary        = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFBAD9F1); // Light Steel Blue

  static const Color secondary          = Color(0xFF5F91B8);
  static const Color onSecondary        = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFBAD9F1);

  // ── Tertiary colors (Turuncu sızıntısını önlemek için) ──
  static const Color tertiary           = Color(0xFF5F91B8);
  static const Color onTertiary         = Color(0xFFFFFFFF);
  static const Color tertiaryContainer  = Color(0xFFBAD9F1);

  static const Color surface    = Color(0xFFF8F9FF);
  static const Color onSurface  = Color(0xFF191C20);
  static const Color background = Color(0xFFF8F9FF);

  static const Color error   = Color(0xFFB3261E);
  static const Color onError = Color(0xFFFFFFFF);

  // ── Oyun renkleri ───────────────────────────────────────
  /// Hücre değeri 1 (ikili renk sistemi: mavi)
  static const Color cellOne  = Color(0xFF5F91B8);

  /// Hücre değeri 0 (ikili renk sistemi: açık gri-beyaz)
  static const Color cellZero      = Color(0xFFE8EAED);
  static const Color cellZeroDark  = Color(0xFF2C2C2C); // Koyu mod için gri

  /// Boş hücre arka planı
  static const Color cellEmpty     = Color(0xFFFFFFFF);
  static const Color cellEmptyDark = Color(0xFF1A1A1A); // Koyu mod için zemin

  /// Kural ihlali — Amber (kırmızı değil!)
  static const Color ruleViolation = Color(0xFFFFA000);

  /// Tamamlama / doğru
  static const Color success = Color(0xFF34A853);

  // ── Zorluk renkleri ─────────────────────────────────────
  static const Color difficultyEasy   = Color(0xFF4CAF50);
  static const Color difficultyMedium = Color(0xFF5F91B8);
  static const Color difficultyHard   = Color(0xFFF44336);
  static const Color difficultyExpert = Color(0xFF9C27B0);

  // ── Renk körü paleti (Wong, deuteranopia/protanopia güvenli) ──
  /// Renk körü modunda hücre değeri 1 — koyu mavi
  static const Color cellOneColorBlind  = Color(0xFF0072B2);

  /// Renk körü modunda hücre değeri 0 — turuncu/amber
  static const Color cellZeroColorBlind = Color(0xFFE69F00);
}
