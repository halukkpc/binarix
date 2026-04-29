import 'package:flutter/material.dart';
import 'package:binarix/utils/app_text_style.dart';

class AppTypography {
  static TextTheme get textTheme => TextTheme(
    displayLarge: AppTextStyle.bold(fontSize: 57),
    displayMedium: AppTextStyle.bold(fontSize: 45),
    displaySmall: AppTextStyle.bold(fontSize: 36),
    headlineLarge: AppTextStyle.bold(fontSize: 32),
    headlineMedium: AppTextStyle.semiBold(fontSize: 28),
    headlineSmall: AppTextStyle.semiBold(fontSize: 24),
    titleLarge: AppTextStyle.semiBold(fontSize: 22),
    titleMedium: AppTextStyle.semiBold(fontSize: 18),
    titleSmall: AppTextStyle.semiBold(fontSize: 16),
    bodyLarge: AppTextStyle.regular(fontSize: 16),
    bodyMedium: AppTextStyle.regular(fontSize: 14),
    bodySmall: AppTextStyle.regular(fontSize: 12),
    labelLarge: AppTextStyle.semiBold(fontSize: 14),
    labelMedium: AppTextStyle.semiBold(fontSize: 12),
    labelSmall: AppTextStyle.semiBold(fontSize: 11),
  );

  // Special
  static TextStyle get timer => AppTextStyle.bold(fontSize: 48, letterSpacing: 2);
  static TextStyle get score => AppTextStyle.bold(fontSize: 24);
  static TextStyle get hint => AppTextStyle.regular(fontSize: 13, color: Colors.grey);
}