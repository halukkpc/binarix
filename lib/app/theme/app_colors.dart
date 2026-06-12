import 'package:flutter/material.dart';

/// Cottagecore — Cozy/Soft renk paleti.
/// Sıcak, yumuşak tonlar; pastel comfort.
abstract final class AppColors {
  // ── Seed rengi ──────────────────────────────────────────
  static const Color seed = Color(0xFF8BB4D8); // Cozy Blue (daha koyu)

  // ── Light scheme ────────────────────────────────────────
  static const Color primary          = Color(0xFF8BB4D8); // Cozy Blue
  static const Color onPrimary        = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFBAD9F1);

  static const Color secondary          = Color(0xFFE8B4B8); // Dusty Rose
  static const Color onSecondary        = Color(0xFF2D3436);
  static const Color secondaryContainer = Color(0xFFFFF0F0);

  // ── Tertiary colors ────────────────────────────────────
  static const Color tertiary           = Color(0xFFD4B8A8); // Taupe
  static const Color onTertiary         = Color(0xFF2D3436);
  static const Color tertiaryContainer  = Color(0xFFFAF4F0);

  // ── Surface & Background ────────────────────────────
  static const Color surface    = Color(0xFFFFF9F5); // Warm White
  static const Color onSurface  = Color(0xFF2D3436);
  static const Color background = Color(0xFFFDF6F0); // Warm Cream

  // ── Semantic Colors ───────────────────────────────────
  static const Color error   = Color(0xFFE57373);
  static const Color onError = Color(0xFFFFFFFF);

  // ── Oyun renkleri ───────────────────────────────────────
  /// Hücre değeri 1 — Splash ekranıyla eşleşen pembe
  static const Color cellOne  = Color(0xFFC47B8F);

  /// Hücre değeri 0 — Splash ekranıyla eşleşen mavi
  static const Color cellZero      = Color(0xFF7BA7C4);
  static const Color cellZeroDark  = Color(0xFF3A4A5A);

  /// Boş hücre arka planı
  static const Color cellEmpty     = Color(0xFFFFF9F5);
  static const Color cellEmptyDark = Color(0xFF2A2826);

  /// Kural ihlali — Soft Amber
  static const Color ruleViolation = Color(0xFFFFB74D);

  /// Tamamlama — Soft Mint
  static const Color success = Color(0xFFA8E6CF);

  // ── Zorluk renkleri ─────────────────────────────────────
  static const Color difficultyEasy   = Color(0xFFA8E6CF);
  static const Color difficultyMedium = Color(0xFFE8D4A8);
  static const Color difficultyHard   = Color(0xFFE8A8B4);
  static const Color difficultyExpert = Color(0xFFD4B8E8);

  // ── Renk körü paleti (Wong) ───────────────────────────
  static const Color cellOneColorBlind  = Color(0xFF0072B2);
  static const Color cellZeroColorBlind = Color(0xFFE69F00);

  // ── Renk körü zorluk renkleri (Wong 8-renk paleti) ────
  static const Color difficultyEasyColorBlind   = Color(0xFF009E73); // Mavi-yeşil
  static const Color difficultyMediumColorBlind = Color(0xFFE69F00); // Turuncu
  static const Color difficultyHardColorBlind   = Color(0xFF0072B2); // Mavi
  static const Color difficultyExpertColorBlind = Color(0xFFD55E00); // Vermilyon
}
