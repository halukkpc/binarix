import 'package:flutter/material.dart';

import 'package:binarix/app/theme/app_colors.dart';
import 'package:binarix/app/theme/app_typography.dart';

/// Uygulama tema fabrikası — Cottagecore
///
/// Yalnızca `useMaterial3: true` — Material 2 desteklenmez.
abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor:   AppColors.seed,
      brightness:  Brightness.light,
      primary:     AppColors.primary,
      onPrimary:   AppColors.onPrimary,
      secondary:   AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      error:       AppColors.error,
      onError:     AppColors.onError,
      surface:     AppColors.surface,
      onSurface:   AppColors.onSurface,
    );

    return ThemeData(
      useMaterial3:  true,
      colorScheme:   colorScheme,
      textTheme:     AppTypography.textTheme,
      scaffoldBackgroundColor: AppColors.background,

      // AppBar
      appBarTheme: AppBarTheme(
        centerTitle:  true,
        elevation:    0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: AppTypography.textTheme.titleLarge,
      ),

      // Card — yumuşak köşe + soft shadow
      cardTheme: CardThemeData(
        elevation:    2,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: colorScheme.surface,
      ),

      // FilledButton — daha yuvarlak
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(120, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: AppTypography.textTheme.labelLarge,
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.1),
        ),
      ),

      // OutlinedButton
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(120, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: AppTypography.textTheme.labelLarge,
        ),
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor:  AppColors.seed,
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme:  colorScheme,
      textTheme:    AppTypography.textTheme,

      appBarTheme: AppBarTheme(
        centerTitle:     true,
        elevation:       0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle:  AppTypography.textTheme.titleLarge,
      ),

      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
