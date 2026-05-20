import 'package:flutter/material.dart';
import 'package:binarix/utils/app_text_style.dart';

class AppTextStyles {
  // Display styles
  static TextStyle get displayLarge => AppTextStyle.bold(
        fontSize: 57,
        color: Colors.black,
      );

  static TextStyle get displayMedium => AppTextStyle.semiBold(
        fontSize: 45,
        color: Colors.black,
      );

  static TextStyle get displaySmall => AppTextStyle.semiBold(
        fontSize: 36,
        color: Colors.black,
      );

  // Headline styles
  static TextStyle get headlineLarge => AppTextStyle.bold(
        fontSize: 32,
        color: Colors.black,
      );

  static TextStyle get headlineMedium => AppTextStyle.semiBold(
        fontSize: 28,
        color: Colors.black,
      );

  static TextStyle get headlineSmall => AppTextStyle.semiBold(
        fontSize: 24,
        color: Colors.black,
      );

  // Title styles
  static TextStyle get titleLarge => AppTextStyle.semiBold(
        fontSize: 20,
        color: Colors.black,
      );

  static TextStyle get titleMedium => AppTextStyle.semiBold(
        fontSize: 18,
        color: Colors.black,
      );

  static TextStyle get titleSmall => AppTextStyle.semiBold(
        fontSize: 16,
        color: Colors.black,
      );

  // Body styles
  static TextStyle get bodyLarge => AppTextStyle.regular(
        fontSize: 16,
        color: Colors.black,
      );

  static TextStyle get bodyMedium => AppTextStyle.regular(
        fontSize: 14,
        color: Colors.black,
      );

  static TextStyle get bodySmall => AppTextStyle.regular(
        fontSize: 12,
        color: Colors.grey,
      );

  // Label styles
  static TextStyle get labelLarge => AppTextStyle.semiBold(
        fontSize: 14,
        color: Colors.black,
      );

  static TextStyle get labelMedium => AppTextStyle.semiBold(
        fontSize: 12,
        color: Colors.black,
      );

  static TextStyle get labelSmall => AppTextStyle.semiBold(
        fontSize: 11,
        color: Colors.grey,
      );

  // Timer display (letterSpacing copyWith ile)
  static TextStyle get timerDisplay => AppTextStyle.bold(
        fontSize: 48,
        color: Colors.black,
      ).copyWith(letterSpacing: 2);

  // Completion stat
  static TextStyle get completionStat => AppTextStyle.bold(
        fontSize: 24,
        color: Colors.green,
      );

  // Cell value (dynamic font size)
  static TextStyle cellValue({required double fontSize}) => AppTextStyle.bold(
        fontSize: fontSize,
        color: Colors.black,
      );
}