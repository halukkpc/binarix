import 'package:flutter/material.dart';
import 'package:binarix/utils/app_text_style.dart';

class AppTypography {
  // Display
  static TextStyle get displayLarge => AppTextStyle.bold(fontSize: 57);
  static TextStyle get displayMedium => AppTextStyle.bold(fontSize: 45);
  static TextStyle get displaySmall => AppTextStyle.bold(fontSize: 36);
  
  // Headline
  static TextStyle get headlineLarge => AppTextStyle.bold(fontSize: 32);
  static TextStyle get headlineMedium => AppTextStyle.semiBold(fontSize: 28);
  static TextStyle get headlineSmall => AppTextStyle.semiBold(fontSize: 24);
  
  // Title
  static TextStyle get titleLarge => AppTextStyle.semiBold(fontSize: 22);
  static TextStyle get titleMedium => AppTextStyle.semiBold(fontSize: 18);
  static TextStyle get titleSmall => AppTextStyle.semiBold(fontSize: 16);
  
  // Body
  static TextStyle get bodyLarge => AppTextStyle.regular(fontSize: 16);
  static TextStyle get bodyMedium => AppTextStyle.regular(fontSize: 14);
  static TextStyle get bodySmall => AppTextStyle.regular(fontSize: 12);
  
  // Label
  static TextStyle get labelLarge => AppTextStyle.semiBold(fontSize: 14);
  static TextStyle get labelMedium => AppTextStyle.semiBold(fontSize: 12);
  static TextStyle get labelSmall => AppTextStyle.semiBold(fontSize: 11);
  
  // Special
  static TextStyle get timer => AppTextStyle.bold(fontSize: 48, letterSpacing: 2);
  static TextStyle get score => AppTextStyle.bold(fontSize: 24);
  static TextStyle get hint => AppTextStyle.regular(fontSize: 13, color: Colors.grey);
}