import 'package:flutter/material.dart';

/// "Gazete kâğıdı" tasarım sisteminin renkleri.
///
/// Tema uzantısı olarak [ThemeData]'ya eklenir; widget'lar
/// `PaperPalette.of(context)` ile okur. Açık temanın zemini sabit
/// adaçayı yeşilidir.
@immutable
class PaperPalette extends ThemeExtension<PaperPalette> {
  /// Ekran zemini.
  final Color bg;

  /// Izgara hücresi / kart içi (krem).
  final Color cell;

  /// Ana mürekkep — metin, kalın çizgiler, dolu butonlar.
  final Color ink;

  /// Mürekkep üzerindeki metin (dolu buton yazısı).
  final Color onInk;

  /// İkincil metin (mono alt başlıklar, açıklamalar).
  final Color muted;

  /// Pasif öğeler (devre dışı buton kenarı, gelecek günler).
  final Color faint;

  /// İnce ızgara çizgisi.
  final Color line;

  /// Seçili satır/sütun vurgusu.
  final Color highlight;

  /// Seçili hücre zemini.
  final Color selected;

  /// Seçili hücre kenarı.
  final Color selectedBorder;

  /// Vurgu kırmızısı (bugün, hata, son gün çubuğu).
  final Color red;

  /// Oyuncunun yerleştirdiği rakam.
  final Color blue;

  const PaperPalette({
    required this.bg,
    required this.cell,
    required this.ink,
    required this.onInk,
    required this.muted,
    required this.faint,
    required this.line,
    required this.highlight,
    required this.selected,
    required this.selectedBorder,
    required this.red,
    required this.blue,
  });

  static const PaperPalette light = PaperPalette(
        bg:             Color(0xFFDCE2DA), // adaçayı
        cell:           Color(0xFFFAF9F4),
        ink:            Color(0xFF1B1B1A),
        onInk:          Color(0xFFF6F4EC),
        muted:          Color(0xFF55574F),
        faint:          Color(0xFFB2AE9C),
        line:           Color(0xFFD3CFBF),
        highlight:      Color(0xFFEDE6DA),
        selected:       Color(0xFFF3D7CF),
        selectedBorder: Color(0xFF8E4B45),
        red:            Color(0xFFC8371F),
        blue:           Color(0xFF2C5578),
      );

  static const PaperPalette dark = PaperPalette(
    bg:             Color(0xFF161715),
    cell:           Color(0xFF222320),
    ink:            Color(0xFFECE9DF),
    onInk:          Color(0xFF161715),
    muted:          Color(0xFFA3A397),
    faint:          Color(0xFF55564F),
    line:           Color(0xFF3A3B36),
    highlight:      Color(0xFF2D2C27),
    selected:       Color(0xFF4A302B),
    selectedBorder: Color(0xFFD9897D),
    red:            Color(0xFFE5583D),
    blue:           Color(0xFF8DB6DC),
  );

  static PaperPalette of(BuildContext context) =>
      Theme.of(context).extension<PaperPalette>() ??
      PaperPalette.light;

  @override
  PaperPalette copyWith({
    Color? bg,
    Color? cell,
    Color? ink,
    Color? onInk,
    Color? muted,
    Color? faint,
    Color? line,
    Color? highlight,
    Color? selected,
    Color? selectedBorder,
    Color? red,
    Color? blue,
  }) =>
      PaperPalette(
        bg:             bg ?? this.bg,
        cell:           cell ?? this.cell,
        ink:            ink ?? this.ink,
        onInk:          onInk ?? this.onInk,
        muted:          muted ?? this.muted,
        faint:          faint ?? this.faint,
        line:           line ?? this.line,
        highlight:      highlight ?? this.highlight,
        selected:       selected ?? this.selected,
        selectedBorder: selectedBorder ?? this.selectedBorder,
        red:            red ?? this.red,
        blue:           blue ?? this.blue,
      );

  @override
  PaperPalette lerp(ThemeExtension<PaperPalette>? other, double t) {
    if (other is! PaperPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return PaperPalette(
      bg:             l(bg, other.bg),
      cell:           l(cell, other.cell),
      ink:            l(ink, other.ink),
      onInk:          l(onInk, other.onInk),
      muted:          l(muted, other.muted),
      faint:          l(faint, other.faint),
      line:           l(line, other.line),
      highlight:      l(highlight, other.highlight),
      selected:       l(selected, other.selected),
      selectedBorder: l(selectedBorder, other.selectedBorder),
      red:            l(red, other.red),
      blue:           l(blue, other.blue),
    );
  }
}

/// Tasarımın üç yazı ailesi:
/// - **Display** (ArchivoCondensed): dev başlıklar, kart başlıkları.
/// - **Body** (Archivo): düz metin, satır başlıkları, butonlar.
/// - **Mono** (JetBrainsMono): tarih, sayaç, küçük etiketler.
abstract final class PaperText {
  static const String display = 'ArchivoCondensed';
  static const String body    = 'Archivo';
  static const String mono    = 'JetBrainsMono';

  /// Sayfa başlığı — "BINARIX", "ARŞİV" (büyük harf, çok kalın, dar).
  static TextStyle masthead(Color c, {double size = 50}) => TextStyle(
        fontFamily: display,
        fontWeight: FontWeight.w900,
        fontSize: size,
        height: 0.92,
        letterSpacing: -0.8,
        color: c,
      );

  /// Bölüm / kart başlığı — "Günün bulmacası", "Yeni oyun".
  static TextStyle headline(Color c, {double size = 23}) => TextStyle(
        fontFamily: display,
        fontWeight: FontWeight.w800,
        fontSize: size,
        height: 1.05,
        letterSpacing: -0.4,
        color: c,
      );

  /// Gövde metni.
  static TextStyle text(Color c, {double size = 15, FontWeight weight = FontWeight.w400, double height = 1.45}) =>
      TextStyle(
        fontFamily: body,
        fontWeight: weight,
        fontSize: size,
        height: height,
        color: c,
      );

  /// Ayar satırı başlığı / güçlü gövde.
  static TextStyle strong(Color c, {double size = 17}) => TextStyle(
        fontFamily: body,
        fontWeight: FontWeight.w700,
        fontSize: size,
        height: 1.2,
        letterSpacing: -0.2,
        color: c,
      );

  /// Mono etiket — "Sayı 341", "Orta · 32 ipucu".
  static TextStyle monoStyle(Color c, {double size = 12, FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: mono,
        fontWeight: weight,
        fontSize: size,
        height: 1.35,
        color: c,
      );

  /// Izgara rakamı.
  static TextStyle digit(Color c, double size, {FontWeight weight = FontWeight.w600}) => TextStyle(
        fontFamily: body,
        fontWeight: weight,
        fontSize: size,
        height: 1.0,
        color: c,
      );
}

/// Tasarımda tekrar eden ölçüler.
abstract final class PaperMetrics {
  /// Kalın çizgi (başlık altı, ızgara çerçevesi).
  static const double rule = 2.5;

  /// Kart / buton kenarı.
  static const double border = 2.0;

  /// Köşe yarıçapı.
  static const double radius = 4.0;

  /// Sayfa yatay kenar boşluğu.
  static const double gutter = 20.0;

  static const BorderRadius br = BorderRadius.all(Radius.circular(radius));
}
