import 'package:flutter/material.dart';

/// Binarix Renk Token Sistemi — Cottagecore
abstract final class ColorTokens {
  // ─── GLOBAL TOKENLAR (Ham Renkler) ───
  static const Color _dustyRose      = Color(0xFFE8B4B8);
  static const Color _dustyRoseLight = Color(0xFFF5E0E0);
  static const Color _dustyRoseDark  = Color(0xFFD498A0);
  static const Color _babyBlue       = Color(0xFFB8D4E8);
  static const Color _softGray       = Color(0xFFF5F2F0);
  static const Color _warmCream     = Color(0xFFFDF6F0);
  static const Color _apricot        = Color(0xFFF5D4A8);
  static const Color _mint          = Color(0xFFA8E6CF);
  static const Color _textPrimary    = Color(0xFF2D3436);
  static const Color _textSecondary  = Color(0xFF636E72);
  static const Color _textOnPrimary  = Color(0xFFFFFFFF);

  // ─── PUBLIC ACCESSORS ───
  static const Color primary = _dustyRose;
  static const Color primaryLight = _dustyRoseLight;
  static const Color onPrimary = _textOnPrimary;
  static const Color secondary = _babyBlue;

  // ─── LIGHT THEME SEMANTICS ───
  static const Color lightBackground = _warmCream;
  static const Color lightSurface    = Color(0xFFFFF9F5);
  static const Color lightOutline    = Color(0xFFE8E0D8);
  static const Color lightText       = _textPrimary;

  // ─── DARK THEME SEMANTICS ───
  static const Color darkBackground  = Color(0xFF1A1816);
  static const Color darkSurface     = Color(0xFF242220);
  static const Color darkOutline     = Color(0xFF3A3634);
  static const Color darkText        = Color(0xFFF0E8E0);
  static const Color darkEmptyCell   = Color(0xFF2A2826);

  // ─── BİLEŞEN ÖZEL TOKENLARI ───
  static Color getCellEmpty(bool isDark) => isDark ? darkEmptyCell : _softGray;
  static const Color cellFilled1 = _dustyRose;
  static const Color cellError   = _apricot;
}