import 'package:flutter/material.dart';

/// Binarix Renk Token Sistemi — Cottagecore (Cozy Blue)
abstract final class ColorTokens {
  // ─── GLOBAL TOKENLAR (Ham Renkler) ───
  static const Color _dustyRose      = Color(0xFFE8B4B8);
  static const Color _dustyRoseLight = Color(0xFFFFF0F0);
  static const Color _dustyRoseDark  = Color(0xFFD498A0);
  static const Color _babyBlue       = Color(0xFF8BB4D8); // Daha koyu Cozy Blue
  static const Color _babyBlueDark = Color(0xFF6A94B8);
  static const Color _softGray     = Color(0xFFF5F2F0);
  static const Color _warmCream   = Color(0xFFFDF6F0);
  static const Color _apricot    = Color(0xFFF5D4A8);
  static const Color _mint     = Color(0xFFA8E6CF);
  static const Color _textPrimary       = Color(0xFF2D3436);
  static const Color _textSecondary   = Color(0xFF636E72);
  static const Color _textOnPrimary   = Color(0xFFFFFFFF);

  // ─── PUBLIC ACCESSORS ───
  static const Color primary = _babyBlue; // Cozy Blue (daha koyu)
  static const Color primaryLight = _dustyRose; // Dusty Rose for secondary
  static const Color primaryDark = _babyBlueDark;
  static const Color onPrimary = _textPrimary; // Dark text for Cozy Blue
  static const Color onPrimaryDk = _textOnPrimary; // White text for dark
  static const Color secondary = _dustyRose;
  static const Color cellZero = _babyBlue;
  
  // ─── LIGHT THEME SEMANTICS ───
  static const Color background = _warmCream;
  static const Color surface = Color(0xFFFFF9F5);
  static const Color error = _apricot;
  static const Color errorContainer = Color(0xFFFFF3E0);
  static const Color onSurface = _textPrimary;
  static const Color onSurfaceVariant = _textSecondary;
  static const Color outline = Color(0xFFE8E0D8);
  static const Color outlineVariant = Color(0xFFD8D0C8);
  static const Color successColor = _mint;

  // ─── DARK THEME SEMANTICS ───
  static const Color backgroundDk = Color(0xFF1A1816);
  static const Color surfaceDk = Color(0xFF242220);
  static const Color primaryDk = _babyBlue;
  static const Color primaryLightDk = _dustyRose;
  static const Color primaryDarkDk = _babyBlueDark;
  static const Color errorDk = _apricot;
  static const Color errorContainerDk = Color(0xFF4A3A20);
  static const Color onSurfaceDk = Color(0xFFF0E8E0);
  static const Color onSurfaceVariantDk = _textSecondary;
  static const Color outlineDk = Color(0xFF3A3634);
  static const Color outlineVariantDk = Color(0xFF4A4642);

  // ─── BİLEŞEN ÖZEL TOKENLARI ───
  static Color getCellEmpty(bool isDark) => isDark ? const Color(0xFF2A2826) : _softGray;
  static const Color cellEmpty            = _softGray;
  static const Color cellFixed            = Color(0xFFE0DBD5);
  static const Color cellFilled1          = _dustyRose;
  static const Color cellFilled0          = _babyBlue;
  static const Color cellOneColorBlind    = Color(0xFFE8A040);
  static const Color cellZeroColorBlind   = Color(0xFF4A90C8);
  static const Color cellTextOn1          = _textPrimary;
  static const Color cellTextOn0          = _textPrimary;
  static const Color cellError            = _apricot;
  static const Color gridBackground       = Color(0xFFECE8E2);

  // Button tokens
  static const Color buttonActive = _babyBlue;
  static const Color buttonInactive = Color(0xFFE8E0D8);
  static const Color buttonTextActive = _textPrimary;
  static const Color buttonTextInactive = _textPrimary;
}