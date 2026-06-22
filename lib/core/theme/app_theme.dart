import 'package:flutter/material.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// Uygulama tema fabrikası — ColorTokens + AppTextStyles + Spacing birleşimi.
///
/// Kullanım:
/// ```dart
/// MaterialApp(
///   theme:      AppCoreTheme.lightTheme(),
///   darkTheme:  AppCoreTheme.darkTheme(),
///   themeMode:  ThemeMode.system,
/// )
/// ```
abstract final class AppCoreTheme {
  // ── Light Theme ───────────────────────────────────────────────────────────

  static ThemeData lightTheme() {
    const cs = ColorScheme(
      brightness: Brightness.light,
      primary: ColorTokens.primary,
      onPrimary: ColorTokens.onPrimary,
      primaryContainer: ColorTokens.primaryLight,
      onPrimaryContainer: ColorTokens.onSurface,
      secondary: ColorTokens.primaryDark,
      onSecondary: ColorTokens.onPrimary,
      secondaryContainer: ColorTokens.errorContainer,
      onSecondaryContainer: ColorTokens.onSurface,
      error: ColorTokens.error,
      onError: ColorTokens.onPrimary,
      errorContainer: ColorTokens.errorContainer,
      onErrorContainer: ColorTokens.onSurface,
      surface: ColorTokens.surface,
      onSurface: ColorTokens.onSurface,
      onSurfaceVariant: ColorTokens.onSurfaceVariant,
      outline: ColorTokens.outline,
      outlineVariant: ColorTokens.outline,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: ColorTokens.onSurface,
      onInverseSurface: ColorTokens.surface,
      inversePrimary: ColorTokens.primaryLight,
    );

    // Şeffaf: gerçek arka plan [SoftBubbleBackground] tarafından
    // MaterialApp.builder seviyesinde, tüm ekranların altında çizilir.
    return _buildTheme(cs, Colors.transparent);
  }

  // ── Dark Theme ────────────────────────────────────────────────────────────

  static ThemeData darkTheme() {
    const cs = ColorScheme(
      brightness: Brightness.dark,
      primary: ColorTokens.primaryDk,
      onPrimary: ColorTokens.onPrimaryDk,
      primaryContainer: ColorTokens.primaryLightDk,
      onPrimaryContainer: ColorTokens.onSurfaceDk,
      secondary: ColorTokens.primaryDarkDk,
      onSecondary: ColorTokens.onPrimaryDk,
      secondaryContainer: ColorTokens.errorContainerDk,
      onSecondaryContainer: ColorTokens.onSurfaceDk,
      error: ColorTokens.errorDk,
      onError: ColorTokens.onPrimaryDk,
      errorContainer: ColorTokens.errorContainerDk,
      onErrorContainer: ColorTokens.onSurfaceDk,
      surface: ColorTokens.surfaceDk,
      onSurface: ColorTokens.onSurfaceDk,
      onSurfaceVariant: ColorTokens.onSurfaceVariantDk,
      outline: ColorTokens.outlineDk,
      outlineVariant: ColorTokens.outlineDk,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: ColorTokens.onSurfaceDk,
      onInverseSurface: ColorTokens.surfaceDk,
      inversePrimary: ColorTokens.primaryLightDk,
    );

    return _buildTheme(cs, ColorTokens.backgroundDk);
  }

  // ── Ortak ThemeData inşası ────────────────────────────────────────────────

  static ThemeData _buildTheme(ColorScheme cs, Color scaffoldBg) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      textTheme: _buildTextTheme(cs),
      scaffoldBackgroundColor: scaffoldBg,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _FadeTransitionsBuilder(),
          TargetPlatform.iOS:     _FadeTransitionsBuilder(),
        },
      ),

      // AppBar — transparent, elevation 0
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: cs.onSurface,
        titleTextStyle: AppTextStyles.titleLarge.copyWith(color: cs.onSurface),
      ),

      // Card — surface rengi, cömert radius (büyük kart köşeleri)
      cardTheme: CardThemeData(
        elevation: 0,
        color: cs.surface,
        shadowColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: Spacing.brXl),
      ),

      // ElevatedButton — Steel Blue, border radius 12dp
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          minimumSize: const Size(120, 48),
          shape: const RoundedRectangleBorder(borderRadius: Spacing.brMd),
          textStyle: AppTextStyles.labelLarge,
          elevation: 2,
        ),
      ),

      // FilledButton
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(120, 48),
          shape: const RoundedRectangleBorder(borderRadius: Spacing.brMd),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),

      // OutlinedButton
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(120, 48),
          shape: const RoundedRectangleBorder(borderRadius: Spacing.brMd),
          textStyle: AppTextStyles.labelLarge,
          side: BorderSide(color: cs.outline),
        ),
      ),

      // TextButton
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: AppTextStyles.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: Spacing.brMd),
        ),
      ),

      // NavigationBar — custom bottom bar
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cs.surface,
        indicatorColor: cs.primary.withAlpha(30), // ~%12 opacity
        labelTextStyle: WidgetStateProperty.all(AppTextStyles.labelSmall),
        elevation: 0,
      ),

      // InputDecoration
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: Spacing.brMd,
          borderSide: BorderSide(color: cs.outline),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.sm,
        ),
      ),
    );
  }

  /// TextTheme oluştur — AppTextStyles kullanarak
  static TextTheme _buildTextTheme(ColorScheme cs) {
    return TextTheme(
      displayLarge: AppTextStyles.displayLarge.copyWith(color: cs.onSurface),
      displayMedium: AppTextStyles.displayMedium.copyWith(color: cs.onSurface),
      displaySmall: AppTextStyles.displaySmall.copyWith(color: cs.onSurface),
      headlineLarge: AppTextStyles.headlineLarge.copyWith(color: cs.onSurface),
      headlineMedium: AppTextStyles.headlineMedium.copyWith(color: cs.onSurface),
      headlineSmall: AppTextStyles.headlineSmall.copyWith(color: cs.onSurface),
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