import 'package:flutter/material.dart';

/// Binarix Renk Token Sistemi.
///
/// Marka DNA'sı: periwinkle "0" karosu + peach "1" karosu, indigo primary,
/// turuncu accent. Tüm renkler tasarım token kaynağından (colors.css) alınmıştır.
abstract final class ColorTokens {
  // ─── HAM RENK SKALASI (private) ───
  static const Color _blue100 = Color(0xFFDFE8F1);
  static const Color _blue600 = Color(0xFF5079A2); // primary (WCAG AA: beyaz üstüne 4.57)
  static const Color _blue700 = Color(0xFF406B96);
  static const Color _blue800 = Color(0xFF315477);
  static const Color _blue900 = Color(0xFF223D58);

  static const Color _orange100 = Color(0xFFFCE0D2);
  static const Color _orange400 = Color(0xFFF79E72); // = tile-one
  static const Color _orange500 = Color(0xFFF2854F); // accent
  static const Color _orange600 = Color(0xFFE56E38);
  static const Color _orange700 = Color(0xFFC2592A);

  static const Color _green500 = Color(0xFF3DA873);
  static const Color _green600 = Color(0xFF2F8C5E);
  static const Color _red400 = Color(0xFFF0766A);
  static const Color _red500 = Color(0xFFE5564A);
  static const Color _red600 = Color(0xFFC83E34);
  static const Color _cyan500 = Color(0xFF22B8C2);
  static const Color _gold500 = Color(0xFFF5B73A);

  static const Color _ink50 = Color(0xFFF6F7FC);
  static const Color _ink100 = Color(0xFFEEF0F8);
  static const Color _ink200 = Color(0xFFE2E4EF);
  static const Color _ink300 = Color(0xFFC4C8DC);
  static const Color _ink400 = Color(0xFF9A9EBA);
  static const Color _ink500 = Color(0xFF71759A);
  static const Color _ink550 = Color(0xFF686C8E); // text-muted (light) — WCAG AA: bg üstüne 4.64
  static const Color _ink600 = Color(0xFF565A7E);
  static const Color _ink700 = Color(0xFF3D4163);
  static const Color _ink800 = Color(0xFF2C2F4D);
  static const Color _ink900 = Color(0xFF1B1D33);

  // ─── MARKA KARO RENKLERİ ───
  /// "0" karosu — periwinkle
  static const Color tileZero = Color(0xFF95B5D6);
  static const Color tileZeroInk = Color(0xFF4675A4);
  /// "1" karosu — peach
  static const Color tileOne = _orange400;
  static const Color tileOneInk = Color(0xFFB65A31);

  // ─── PRIMARY (indigo) ───
  static const Color primary = _blue600;
  static const Color primaryDark = _blue800; // basılı / chunky edge
  static const Color primaryLight = _blue100; // soft container
  static const Color onPrimary = Colors.white;

  // ─── ACCENT (turuncu) ───
  static const Color accent = _orange500;
  static const Color accentDark = _orange700; // basılı / chunky edge
  static const Color accentLight = _orange100;
  static const Color onAccent = Colors.white;

  // ─── STATUS ───
  static const Color successColor = _green500;
  static const Color successDark = _green600; // "Check" chunky edge
  static const Color successLight = Color(0xFFE0F3EA);
  static const Color error = _red500;
  static const Color errorDark = _red600; // "Give up" chunky edge
  static const Color errorContainer = Color(0xFFFDE3E0);
  static const Color infoColor = _cyan500;
  static const Color coinColor = _gold500;

  // ─── LIGHT THEME — YÜZEYLER & METİN ───
  static const Color background = Color(0xFFF3F4FB); // bg-app
  static const Color backgroundDeep = Color(0xFFE9EBF7); // bg-app-deep
  static const Color surface = Colors.white;
  static const Color surfaceSunken = _ink100;

  static const Color onSurface = _ink900; // text-strong
  static const Color onSurfaceVariant = _ink550; // text-muted
  static const Color onSurfaceFaint = _ink400; // text-faint

  static const Color outline = _ink300; // border-default
  static const Color borderSubtle = _ink200;
  static const Color borderStrong = _ink400;

  // ─── DARK THEME ───
  static const Color backgroundDk = Color(0xFF15162B);
  static const Color backgroundDeepDk = Color(0xFF1E2040);
  static const Color surfaceDk = Color(0xFF232544);
  static const Color surfaceSunkenDk = Color(0xFF1B1D38);

  static const Color primaryDk = Color(0xFF81ADDA);
  static const Color primaryDarkDk = _blue700; // edge (dark mod)
  static const Color primaryLightDk = _blue900;
  static const Color onPrimaryDk = Colors.white;

  static const Color accentDk = _orange400;
  static const Color accentDarkDk = _orange600; // edge (dark mod)
  static const Color accentLightDk = Color(0xFF3D2A22);
  static const Color onAccentDk = _ink900;

  static const Color successColorDk = _green500;
  static const Color successDarkDk = _green600;
  static const Color errorDk = _red400;
  static const Color errorDarkDk = _red600;
  static const Color errorContainerDk = Color(0xFF3A2422);

  static const Color onSurfaceDk = _ink50;
  static const Color onSurfaceVariantDk = _ink400;
  static const Color onSurfaceFaintDk = _ink500;

  static const Color outlineDk = _ink700;
  static const Color borderSubtleDk = _ink800;
  static const Color borderStrongDk = _ink600;

  // ─── BİLEŞEN ÖZEL TOKENLARI ───
  static Color getCellEmpty(bool isDark) => isDark ? cellEmptyDk : cellEmpty;

  static const Color cellEmpty = surfaceSunken;
  static const Color cellEmptyDk = surfaceSunkenDk;
  static const Color cellFixed = _ink200;
  static const Color cellFixedDk = _ink800;

  static const Color cellFilled1 = tileOne;
  static const Color cellFilled0 = tileZero;
  static const Color cellTextOn1 = _ink900;
  static const Color cellTextOn0 = _ink900;
  static const Color cellError = _red500;
  static const Color cellErrorDk = _red400;
  static const Color gridBackground = backgroundDeep;
  static const Color gridBackgroundDk = backgroundDeepDk;

  // Button tokens (pill chip vb.)
  static const Color buttonActive = _blue600;
  static const Color buttonInactive = _ink100;
  static const Color buttonTextActive = Colors.white;
  static const Color buttonTextInactive = _ink700;

  static const Color buttonActiveDk = primaryDk;
  static const Color buttonInactiveDk = _ink800;
  static const Color buttonTextActiveDk = Colors.white;
  static const Color buttonTextInactiveDk = _ink300;

  // ─── ZORLUK RENKLERİ ───
  static const Color difficultyEasy = _green500;
  static const Color difficultyMedium = _gold500;
  static const Color difficultyHard = _orange500;
  static const Color difficultyExpert = _red500;

  // ─── RENK KÖRÜ PALETİ (Wong) ───
  static const Color cellOneColorBlind = Color(0xFF0072B2);
  static const Color cellZeroColorBlind = Color(0xFFE69F00);

  static const Color difficultyEasyColorBlind = Color(0xFF009E73);
  static const Color difficultyMediumColorBlind = Color(0xFFE69F00);
  static const Color difficultyHardColorBlind = Color(0xFF0072B2);
  static const Color difficultyExpertColorBlind = Color(0xFFD55E00);
}
