import 'package:flutter/material.dart';

/// Binarix Renk Token Sistemi
abstract final class ColorTokens {
  // ─── GLOBAL TOKENLAR (Ham Renkler) ───
  static const Color _steelBlue      = Color(0xFF6C9BC2);
  static const Color _steelBlueLight = Color(0xFFA8C8E0);
  static const Color _steelBlueDark  = Color(0xFF4A7BA0);
  static const Color _white          = Color(0xFFFFFFFF);
  static const Color _softGray       = Color(0xFFF2F3F5);
  static const Color _emptyCell      = Color(0xFFE8EAED);
  static const Color _amber          = Color(0xFFF5A623);
  static const Color _amberLight     = Color(0xFFFFF3E0);
  static const Color _success        = Color(0xFF4CAF50);
  static const Color _textPrimary    = Color(0xFF2D3436);
  static const Color _textSecondary  = Color(0xFF636E72);
  static const Color _textOnPrimary  = Color(0xFFFFFFFF);

  // ─── LIGHT THEME SEMANTICS ───
  static const Color lightBackground = _softGray;
  static const Color lightSurface    = _white;
  static const Color lightOutline    = Color(0xFFDFE6E9);
  static const Color lightText       = _textPrimary;

  // ─── DARK THEME SEMANTICS ───
  static const Color darkBackground  = Color(0xFF121212);
  static const Color darkSurface     = Color(0xFF1E1E1E);
  static const Color darkOutline     = Color(0xFF3A3A3A);
  static const Color darkText        = Color(0xFFE0E0E0);
  static const Color darkEmptyCell   = Color(0xFF2A2A2A);

  // ─── THEME DATA MAPPINGS ───
  static ColorScheme get lightScheme => const ColorScheme.light(
        primary: _steelBlue,
        onPrimary: _textOnPrimary,
        primaryContainer: _steelBlueLight,
        secondary: _steelBlue,
        surface: lightSurface,
        background: lightBackground,
        error: _amber,
        onError: _white,
        onSurface: _textPrimary,
        onBackground: _textPrimary,
        outline: lightOutline,
      );

  static ColorScheme get darkScheme => const ColorScheme.dark(
        primary: _steelBlue,
        onPrimary: _textOnPrimary,
        primaryContainer: _steelBlueDark,
        secondary: _steelBlue,
        surface: darkSurface,
        background: darkBackground,
        error: _amber,
        onError: _white,
        onSurface: darkText,
        onBackground: darkText,
        outline: darkOutline,
      );

  // ─── BİLEŞEN ÖZEL TOKENLARI ───
  static Color getCellEmpty(bool isDark) => isDark ? darkEmptyCell : _emptyCell;
  static const Color cellFilled1 = _steelBlue;
  static const Color cellError   = _amber;
}