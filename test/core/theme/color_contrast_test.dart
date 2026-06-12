import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:binarix/core/theme/color_tokens.dart';

/// WCAG 2.1 relative luminance hesaplaması (sRGB → linear RGB → luminance).
double _relativeLuminance(Color color) {
  double channel(double c) {
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = channel(color.r);
  final g = channel(color.g);
  final b = channel(color.b);

  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/// WCAG 2.1 kontrast oranı: (L_açık + 0.05) / (L_koyu + 0.05).
double _contrastRatio(Color a, Color b) {
  final lA = _relativeLuminance(a);
  final lB = _relativeLuminance(b);
  final lighter = math.max(lA, lB);
  final darker = math.min(lA, lB);

  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('ColorTokens WCAG AA Kontrast', () {
    const double aaThreshold = 4.5;

    test('primary / onPrimary (aktif chip, light) >= 4.5', () {
      expect(_contrastRatio(ColorTokens.primary, ColorTokens.onPrimary), greaterThanOrEqualTo(aaThreshold));
    });

    test('background / onSurface (light) >= 4.5', () {
      expect(_contrastRatio(ColorTokens.background, ColorTokens.onSurface), greaterThanOrEqualTo(aaThreshold));
    });

    test('backgroundDk / onSurfaceDk (dark) >= 4.5', () {
      expect(_contrastRatio(ColorTokens.backgroundDk, ColorTokens.onSurfaceDk), greaterThanOrEqualTo(aaThreshold));
    });

    test('background / onSurfaceVariant (light eyebrow etiketleri) >= 4.5', () {
      expect(_contrastRatio(ColorTokens.background, ColorTokens.onSurfaceVariant), greaterThanOrEqualTo(aaThreshold));
    });

    test('backgroundDk / onSurfaceVariantDk (dark eyebrow etiketleri) >= 4.5', () {
      expect(_contrastRatio(ColorTokens.backgroundDk, ColorTokens.onSurfaceVariantDk), greaterThanOrEqualTo(aaThreshold));
    });

    test('buttonInactive / buttonTextInactive >= 4.5', () {
      expect(_contrastRatio(ColorTokens.buttonInactive, ColorTokens.buttonTextInactive), greaterThanOrEqualTo(aaThreshold));
    });
  });
}
