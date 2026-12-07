import 'package:flutter/material.dart';

class AppTextStyle {
  static TextStyle regular({
    double fontSize = 14,
    Color color = Colors.black,
    TextDecoration? decoration,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Archivo',
      fontWeight: FontWeight.w400,
      fontSize: fontSize,
      color: color,
      decoration: decoration,
      letterSpacing: letterSpacing,
    );
  }
  
  static TextStyle semiBold({
    double fontSize = 14,
    Color color = Colors.black,
    TextDecoration? decoration,
  }) {
    return TextStyle(
      fontFamily: 'Archivo',
      fontWeight: FontWeight.w600,
      fontSize: fontSize,
      color: color,
      decoration: decoration,
    );
  }
  
  static TextStyle bold({
    double fontSize = 14,
    Color color = Colors.black,
    TextDecoration? decoration,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Archivo',
      fontWeight: FontWeight.w700,
      fontSize: fontSize,
      color: color,
      decoration: decoration,
      letterSpacing: letterSpacing,
    );
  }
}
