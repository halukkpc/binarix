import 'package:flutter/material.dart';

/// Binarix Renk Token Sistemi — "gazete kâğıdı" tasarımı.
///
/// Tek renkli mürekkep + krem kâğıt; vurgu için yalnızca kırmızı (bugün,
/// hata) ve lacivert (oyuncu rakamı). Yeni ekranlar doğrudan
/// [PaperPalette] (lib/core/theme/paper.dart) kullanır; bu sınıf, eski
/// widget'ların aynı paleti izlemesi için semantik isimleri korur.
abstract final class ColorTokens {
  // ─── HAM RENKLER (private) ───
  static const Color _ink       = Color(0xFF1B1B1A);
  static const Color _inkDeep   = Color(0xFF000000);
  static const Color _cream     = Color(0xFFFAF9F4);
  static const Color _creamDim  = Color(0xFFEFEDE4);
  static const Color _onInk     = Color(0xFFF6F4EC);
  static const Color _muted     = Color(0xFF55574F);
  static const Color _faint     = Color(0xFF8E8C80);
  static const Color _line      = Color(0xFFD3CFBF);
  static const Color _lineSoft  = Color(0xFFE2DED0);
  static const Color _lineHard  = Color(0xFFB2AE9C);
  static const Color _sage      = Color(0xFFDCE2DA);
  static const Color _sageDeep  = Color(0xFFD2D9CF);
  static const Color _tint      = Color(0xFFEDE6DA);
  static const Color _red       = Color(0xFFC8371F);
  static const Color _redDeep   = Color(0xFF9E2A16);
  static const Color _redSoft   = Color(0xFFF3D7CF);
  static const Color _blue      = Color(0xFF2C5578);
  static const Color _green     = Color(0xFF2F7D4F);
  static const Color _greenDeep = Color(0xFF235E3B);

  static const Color _dBg       = Color(0xFF161715);
  static const Color _dBgDeep   = Color(0xFF1C1D1A);
  static const Color _dCell     = Color(0xFF222320);
  static const Color _dInk      = Color(0xFFECE9DF);
  static const Color _dInkDim   = Color(0xFFBEBBB0);
  static const Color _dMuted    = Color(0xFFA3A397);
  static const Color _dFaint    = Color(0xFF6E6E64);
  static const Color _dLine     = Color(0xFF3A3B36);
  static const Color _dLineSoft = Color(0xFF2C2D29);
  static const Color _dLineHard = Color(0xFF55564F);
  static const Color _dTint     = Color(0xFF2D2C27);
  static const Color _dRed      = Color(0xFFE5583D);
  static const Color _dRedSoft  = Color(0xFF4A302B);

  // ─── KARO RENKLERİ (krem hücre, mürekkep rakam) ───
  static const Color tileZero    = _cream;
  static const Color tileZeroInk = _ink;
  static const Color tileOne     = _cream;
  static const Color tileOneInk  = _ink;

  // ─── PRIMARY (mürekkep) ───
  static const Color primary      = _ink;
  static const Color primaryDark  = _inkDeep;
  static const Color primaryLight = _tint;
  static const Color onPrimary    = _onInk;

  // ─── ACCENT (kırmızı) ───
  static const Color accent      = _red;
  static const Color accentDark  = _redDeep;
  static const Color accentLight = _redSoft;
  static const Color onAccent    = Colors.white;

  // ─── STATUS ───
  static const Color successColor   = _green;
  static const Color successDark    = _greenDeep;
  static const Color successLight   = Color(0xFFDDE8DD);
  static const Color error          = _red;
  static const Color errorDark      = _redDeep;
  static const Color errorContainer = _redSoft;
  static const Color infoColor      = _blue;
  static const Color coinColor      = _red;

  // ─── LIGHT — YÜZEYLER & METİN ───
  static const Color background     = _sage;
  static const Color backgroundDeep = _sageDeep;
  static const Color surface        = _cream;
  static const Color surfaceSunken  = _creamDim;

  static const Color onSurface        = _ink;
  static const Color onSurfaceVariant = _muted;
  static const Color onSurfaceFaint   = _faint;

  static const Color outline      = _line;
  static const Color borderSubtle = _lineSoft;
  static const Color borderStrong = _lineHard;

  // ─── DARK ───
  static const Color backgroundDk     = _dBg;
  static const Color backgroundDeepDk = _dBgDeep;
  static const Color surfaceDk        = _dCell;
  static const Color surfaceSunkenDk  = _dBgDeep;

  static const Color primaryDk      = _dInk;
  static const Color primaryDarkDk  = _dInkDim;
  static const Color primaryLightDk = _dTint;
  static const Color onPrimaryDk    = _dBg;

  static const Color accentDk      = _dRed;
  static const Color accentDarkDk  = _red;
  static const Color accentLightDk = _dRedSoft;
  static const Color onAccentDk    = _dBg;

  static const Color successColorDk   = Color(0xFF5FAE7E);
  static const Color successDarkDk    = _green;
  static const Color errorDk          = _dRed;
  static const Color errorDarkDk      = _red;
  static const Color errorContainerDk = _dRedSoft;

  static const Color onSurfaceDk        = _dInk;
  static const Color onSurfaceVariantDk = _dMuted;
  static const Color onSurfaceFaintDk   = _dFaint;

  static const Color outlineDk      = _dLine;
  static const Color borderSubtleDk = _dLineSoft;
  static const Color borderStrongDk = _dLineHard;

  // ─── BİLEŞEN ÖZEL TOKENLARI ───
  static Color getCellEmpty(bool isDark) => isDark ? cellEmptyDk : cellEmpty;

  static const Color cellEmpty   = _cream;
  static const Color cellEmptyDk = _dCell;
  static const Color cellFixed   = _cream;
  static const Color cellFixedDk = _dCell;

  static const Color cellFilled1    = _cream;
  static const Color cellFilled0    = _cream;
  static const Color cellTextOn1    = _ink;
  static const Color cellTextOn0    = _ink;
  static const Color cellError      = _red;
  static const Color cellErrorDk    = _dRed;
  static const Color gridBackground   = _line;
  static const Color gridBackgroundDk = _dLine;

  static const Color buttonActive       = _ink;
  static const Color buttonInactive     = _creamDim;
  static const Color buttonTextActive   = _onInk;
  static const Color buttonTextInactive = _ink;

  static const Color buttonActiveDk       = _dInk;
  static const Color buttonInactiveDk     = _dCell;
  static const Color buttonTextActiveDk   = _dBg;
  static const Color buttonTextInactiveDk = _dInk;

  // ─── ZORLUK RENKLERİ (mürekkep tonları) ───
  static const Color difficultyEasy   = _lineSoft;
  static const Color difficultyMedium = _line;
  static const Color difficultyHard   = _lineHard;
  static const Color difficultyExpert = _red;

  // ─── RENK KÖRÜ PALETİ (Wong) ───
  static const Color cellOneColorBlind  = Color(0xFF0072B2);
  static const Color cellZeroColorBlind = Color(0xFFE69F00);

  static const Color difficultyEasyColorBlind   = Color(0xFF009E73);
  static const Color difficultyMediumColorBlind = Color(0xFFE69F00);
  static const Color difficultyHardColorBlind   = Color(0xFF0072B2);
  static const Color difficultyExpertColorBlind = Color(0xFFD55E00);
}
