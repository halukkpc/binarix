import 'package:flutter/material.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// Uygulama tema fabrikası — "gazete kâğıdı" tasarımı.
///
/// Zemin sabit adaçayı yeşilidir; tüm bileşen renkleri [PaperPalette] tema uzantısı üzerinden okunur.
abstract final class AppCoreTheme {
  static ThemeData lightTheme() {
    const p = PaperPalette.light;
    final cs = ColorScheme(
      brightness: Brightness.light,
      primary: p.ink,
      onPrimary: p.onInk,
      primaryContainer: p.highlight,
      onPrimaryContainer: p.ink,
      secondary: p.ink,
      onSecondary: p.onInk,
      secondaryContainer: p.highlight,
      onSecondaryContainer: p.ink,
      error: p.red,
      onError: Colors.white,
      errorContainer: ColorTokens.errorContainer,
      onErrorContainer: p.ink,
      surface: p.cell,
      onSurface: p.ink,
      onSurfaceVariant: p.muted,
      outline: p.line,
      outlineVariant: p.ink,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: p.ink,
      onInverseSurface: p.onInk,
      inversePrimary: p.highlight,
    );
    return _buildTheme(cs, p);
  }

  static ThemeData darkTheme() {
    const p = PaperPalette.dark;
    final cs = ColorScheme(
      brightness: Brightness.dark,
      primary: p.ink,
      onPrimary: p.onInk,
      primaryContainer: p.highlight,
      onPrimaryContainer: p.ink,
      secondary: p.ink,
      onSecondary: p.onInk,
      secondaryContainer: p.highlight,
      onSecondaryContainer: p.ink,
      error: p.red,
      onError: Colors.white,
      errorContainer: ColorTokens.errorContainerDk,
      onErrorContainer: p.ink,
      surface: p.cell,
      onSurface: p.ink,
      onSurfaceVariant: p.muted,
      outline: p.line,
      outlineVariant: p.ink,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: p.ink,
      onInverseSurface: p.onInk,
      inversePrimary: p.highlight,
    );
    return _buildTheme(cs, p);
  }

  static ThemeData _buildTheme(ColorScheme cs, PaperPalette p) {
    const shape = RoundedRectangleBorder(borderRadius: PaperMetrics.br);
    final inkBorder = BorderSide(color: p.ink, width: PaperMetrics.border);

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      fontFamily: PaperText.body,
      textTheme: _buildTextTheme(cs),
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      extensions: [p],
      splashFactory: NoSplash.splashFactory,
      highlightColor: p.ink.withValues(alpha: 0.06),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _FadeTransitionsBuilder(),
          TargetPlatform.iOS:     _FadeTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: p.ink,
        titleTextStyle: PaperText.headline(p.ink, size: 26),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: p.cell,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: PaperMetrics.br,
          side: inkBorder,
        ),
      ),
      dividerTheme: DividerThemeData(color: p.ink, thickness: 1.5, space: 1.5),
      dialogTheme: DialogThemeData(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: PaperMetrics.br, side: inkBorder),
        titleTextStyle: PaperText.headline(p.ink, size: 28),
        contentTextStyle: PaperText.text(p.ink, size: 16),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(PaperMetrics.radius)),
          side: inkBorder,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.ink,
        contentTextStyle: PaperText.monoStyle(p.onInk, size: 14),
        shape: shape,
        elevation: 0,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.onInk : p.ink,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.ink : p.cell,
        ),
        trackOutlineColor: WidgetStatePropertyAll(p.ink),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.ink),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.ink,
          foregroundColor: p.onInk,
          minimumSize: const Size(120, 52),
          shape: shape,
          textStyle: PaperText.strong(p.onInk, size: 17),
          elevation: 0,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.ink,
          foregroundColor: p.onInk,
          minimumSize: const Size(100, 48),
          shape: shape,
          textStyle: PaperText.strong(p.onInk, size: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(100, 48),
          shape: shape,
          textStyle: PaperText.strong(p.ink, size: 16),
          side: inkBorder,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.ink,
          textStyle: PaperText.strong(p.ink, size: 16),
          shape: shape,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.cell,
        hintStyle: PaperText.monoStyle(p.muted),
        border: OutlineInputBorder(borderRadius: PaperMetrics.br, borderSide: inkBorder),
        enabledBorder: OutlineInputBorder(borderRadius: PaperMetrics.br, borderSide: inkBorder),
        focusedBorder: OutlineInputBorder(borderRadius: PaperMetrics.br, borderSide: inkBorder),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  static TextTheme _buildTextTheme(ColorScheme cs) {
    return TextTheme(
      displayLarge: AppTextStyles.displayLarge.copyWith(color: cs.onSurface),
      displayMedium: AppTextStyles.displayMedium.copyWith(color: cs.onSurface),
      displaySmall: AppTextStyles.displaySmall.copyWith(color: cs.onSurface),
      headlineLarge: PaperText.headline(cs.onSurface, size: 32),
      headlineMedium: PaperText.headline(cs.onSurface, size: 28),
      headlineSmall: PaperText.headline(cs.onSurface, size: 24),
      titleLarge: AppTextStyles.titleLarge.copyWith(color: cs.onSurface),
      titleMedium: AppTextStyles.titleMedium.copyWith(color: cs.onSurface),
      titleSmall: AppTextStyles.titleSmall.copyWith(color: cs.onSurface),
      bodyLarge: AppTextStyles.bodyLarge.copyWith(color: cs.onSurface),
      bodyMedium: AppTextStyles.bodyMedium.copyWith(color: cs.onSurface),
      bodySmall: AppTextStyles.bodySmall.copyWith(color: cs.onSurfaceVariant),
      labelLarge: AppTextStyles.labelLarge.copyWith(color: cs.onSurface),
      labelMedium: AppTextStyles.labelMedium.copyWith(color: cs.onSurface),
      labelSmall: AppTextStyles.labelSmall.copyWith(color: cs.onSurfaceVariant),
    );
  }
}

class _FadeTransitionsBuilder extends PageTransitionsBuilder {
  const _FadeTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
        child:   child,
      );
}
