import 'package:flutter/material.dart';

/// Üç katmanlı renk token sistemi.
///
/// 1. [_G]  Global  — ham renk değerleri (magic number'lar tek yerde)
/// 2. [ColorTokens] Semantik — anlam bazlı referanslar
/// 3. [ColorTokens] Bileşen  — widget bazlı token'lar
///
/// Light ve Dark için ayrı setler: [ColorTokens.light] / [ColorTokens.dark]
abstract final class ColorTokens {
  // ── 1. GLOBAL TOKENLAR ────────────────────────────────────────────────────
  static const Color _steelBlue      = Color(0xFF5F91B8); // Standard Steel Blue
  static const Color _steelBlueLight = Color(0xFFBAD9F1); // Light Steel Blue
  static const Color _steelBlueDark  = Color(0xFF4A8EC4); // Daha yumuşak Steel Blue Dark
  static const Color _white          = Color(0xFFFFFFFF);
  static const Color _softGray       = Color(0xFFF2F3F5);
  static const Color _emptyCellLight = Color(0xFFE8EAED);
  static const Color _emptyCellDark  = Color(0xFF2A2A2A);
  static const Color _amber          = Color(0xFFF5A623);
  static const Color _amberLight     = Color(0xFFBAD9F1); // Şeftali tonu Steel Blue Light ile değiştirildi
  static const Color _success        = Color(0xFF4CAF50);
  static const Color _textPrimary    = Color(0xFF2D3436);
  static const Color _textPrimaryDk  = Color(0xFFE0E0E0);
  static const Color _textSecondary  = Color(0xFF636E72);
  static const Color _textOnPrimary  = Color(0xFFFFFFFF);
  static const Color _outlineLight   = Color(0xFFDFE6E9);
  static const Color _outlineDark    = Color(0xFF3A3A3A);
  static const Color _bgDark         = Color(0xFF121212);
  static const Color _surfaceDark    = Color(0xFF1E1E1E);

  // ── 2. SEMANTİK TOKENLAR — LIGHT ─────────────────────────────────────────
  static const Color primary             = _steelBlue;
  static const Color primaryLight        = _steelBlueLight;
  static const Color primaryDark         = _steelBlueDark;
  static const Color background          = _softGray;
  static const Color surface             = _white;
  static const Color error               = _amber;
  static const Color errorContainer      = _amberLight;
  static const Color onPrimary           = _textOnPrimary;
  static const Color onSurface          = _textPrimary;
  static const Color onSurfaceVariant    = _textSecondary;
  static const Color outline             = _outlineLight;
  static const Color successColor        = _success;

  // ── 2. SEMANTİK TOKENLAR — DARK ──────────────────────────────────────────
  static const Color primaryDk          = _steelBlue;
  static const Color primaryLightDk     = _steelBlueLight;
  static const Color primaryDarkDk      = _steelBlueDark;
  static const Color backgroundDk       = _bgDark;
  static const Color surfaceDk          = _surfaceDark;
  static const Color errorDk            = _amber;
  static const Color errorContainerDk   = _amberLight;
  static const Color onPrimaryDk        = _textOnPrimary;
  static const Color onSurfaceDk        = _textPrimaryDk;
  static const Color onSurfaceVariantDk = _textSecondary;
  static const Color outlineDk          = _outlineDark;

  // ── 3. BİLEŞEN TOKENLARI — LIGHT ─────────────────────────────────────────
  static const Color cellFilled1       = primary;        // değer 1 arka plan
  static const Color cellFilled0       = surface;        // değer 0 arka plan
  static const Color cellEmpty         = _emptyCellLight;
  static const Color cellTextOn1       = onPrimary;
  static const Color cellTextOn0       = onSurface;
  static const Color cellFixed         = primaryLight;   // sabit/ipucu hücre
  static const Color cellPlayer        = primary;        // oyuncu girişi
  static const Color cellError         = _amber;
  static const Color buttonActive      = primary;
  static const Color buttonInactive    = primary;        // Pasif butonlar da primary oldu
  static const Color buttonTextActive  = onPrimary;
  static const Color buttonTextInactive = onPrimary;     // Pasif buton metinleri de beyaz oldu
  static const Color gridBackground    = background;

  // ── Renk körü paleti (Wong, deuteranopia/protanopia güvenli) ─────────────
  /// Değer 1 — koyu mavi
  static const Color cellOneColorBlind  = Color(0xFF0072B2);
  /// Değer 0 — turuncu/amber
  static const Color cellZeroColorBlind = Color(0xFFE69F00);

  // ── 3. BİLEŞEN TOKENLARI — DARK ──────────────────────────────────────────
  static const Color cellFilled1Dk      = primaryDk;
  static const Color cellFilled0Dk      = surfaceDk;
  static const Color cellEmptyDk        = _emptyCellDark;
  static const Color cellTextOn1Dk      = onPrimaryDk;
  static const Color cellTextOn0Dk      = onSurfaceDk;
  static const Color cellFixedDk        = primaryLightDk;
  static const Color cellPlayerDk       = primaryDk;
  static const Color cellErrorDk        = _amber;
  static const Color buttonActiveDk     = primaryDk;
  static const Color buttonInactiveDk   = _outlineDark;
  static const Color buttonTextActiveDk = onPrimaryDk;
  static const Color buttonTextInactiveDk = onSurfaceVariantDk;
  static const Color gridBackgroundDk   = backgroundDk;

  // ── Yardımcı: brightness'a göre token seçimi ─────────────────────────────
  static ColorSet light = const ColorSet._light();
  static ColorSet dark  = const ColorSet._dark();
}

/// Tek bir obje üzerinden tüm token'lara ulaşmak için convenience set.
class ColorSet {
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color background;
  final Color surface;
  final Color error;
  final Color errorContainer;
  final Color onPrimary;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color cellFilled1;
  final Color cellFilled0;
  final Color cellEmpty;
  final Color cellTextOn1;
  final Color cellTextOn0;
  final Color cellFixed;
  final Color cellPlayer;
  final Color cellError;
  final Color buttonActive;
  final Color buttonInactive;
  final Color buttonTextActive;
  final Color buttonTextInactive;
  final Color gridBackground;
  final Color success;

  const ColorSet._light()
      : primary            = ColorTokens.primary,
        primaryLight       = ColorTokens.primaryLight,
        primaryDark        = ColorTokens.primaryDark,
        background         = ColorTokens.background,
        surface            = ColorTokens.surface,
        error              = ColorTokens.error,
        errorContainer     = ColorTokens.errorContainer,
        onPrimary          = ColorTokens.onPrimary,
        onSurface          = ColorTokens.onSurface,
        onSurfaceVariant   = ColorTokens.onSurfaceVariant,
        outline            = ColorTokens.outline,
        cellFilled1        = ColorTokens.cellFilled1,
        cellFilled0        = ColorTokens.cellFilled0,
        cellEmpty          = ColorTokens.cellEmpty,
        cellTextOn1        = ColorTokens.cellTextOn1,
        cellTextOn0        = ColorTokens.cellTextOn0,
        cellFixed          = ColorTokens.cellFixed,
        cellPlayer         = ColorTokens.cellPlayer,
        cellError          = ColorTokens.cellError,
        buttonActive       = ColorTokens.buttonActive,
        buttonInactive     = ColorTokens.buttonInactive,
        buttonTextActive   = ColorTokens.buttonTextActive,
        buttonTextInactive = ColorTokens.buttonTextInactive,
        gridBackground     = ColorTokens.gridBackground,
        success            = ColorTokens.successColor;

  const ColorSet._dark()
      : primary            = ColorTokens.primaryDk,
        primaryLight       = ColorTokens.primaryLightDk,
        primaryDark        = ColorTokens.primaryDarkDk,
        background         = ColorTokens.backgroundDk,
        surface            = ColorTokens.surfaceDk,
        error              = ColorTokens.errorDk,
        errorContainer     = ColorTokens.errorContainerDk,
        onPrimary          = ColorTokens.onPrimaryDk,
        onSurface          = ColorTokens.onSurfaceDk,
        onSurfaceVariant   = ColorTokens.onSurfaceVariantDk,
        outline            = ColorTokens.outlineDk,
        cellFilled1        = ColorTokens.cellFilled1Dk,
        cellFilled0        = ColorTokens.cellFilled0Dk,
        cellEmpty          = ColorTokens.cellEmptyDk,
        cellTextOn1        = ColorTokens.cellTextOn1Dk,
        cellTextOn0        = ColorTokens.cellTextOn0Dk,
        cellFixed          = ColorTokens.cellFixedDk,
        cellPlayer         = ColorTokens.cellPlayerDk,
        cellError          = ColorTokens.cellErrorDk,
        buttonActive       = ColorTokens.buttonActiveDk,
        buttonInactive     = ColorTokens.buttonInactiveDk,
        buttonTextActive   = ColorTokens.buttonTextActiveDk,
        buttonTextInactive = ColorTokens.buttonTextInactiveDk,
        gridBackground     = ColorTokens.gridBackgroundDk,
        success            = ColorTokens.successColor;
}
