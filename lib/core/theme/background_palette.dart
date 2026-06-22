import 'package:flutter/material.dart';

/// "Hataları Göster" tarzı tek-renk ayarların yanına eklenen, açık temada
/// kullanılan yumuşak baloncuk arka plan paleti.
///
/// Her palet bir krem/pastel zemin + 3 baloncuk tonu taşır. Tonlar her zaman
/// çok açık/düşük doygunluktadır ki mavi (primary) ve turuncu (accent/karo)
/// marka renkleriyle çakışmasın.
enum BackgroundPalette {
  vanillaCloud,
  mintCream,
  blushPink,
  lavenderMist,
  skyBlue,
  peachSorbet,
  sageWhisper,
  sandDune,
}

class BackgroundPaletteColors {
  final Color base;
  final Color tone1;
  final Color tone2;
  final Color tone3;

  const BackgroundPaletteColors({
    required this.base,
    required this.tone1,
    required this.tone2,
    required this.tone3,
  });
}

extension BackgroundPaletteX on BackgroundPalette {
  BackgroundPaletteColors get colors => switch (this) {
        BackgroundPalette.vanillaCloud => const BackgroundPaletteColors(
            base:  Color(0xFFFAF6EC),
            tone1: Color(0xFFF3E3C7),
            tone2: Color(0xFFFCEFDB),
            tone3: Color(0xFFEFE2C9),
          ),
        BackgroundPalette.mintCream => const BackgroundPaletteColors(
            base:  Color(0xFFF3FAF6),
            tone1: Color(0xFFD6F0E1),
            tone2: Color(0xFFE8F7EF),
            tone3: Color(0xFFC9E9D9),
          ),
        BackgroundPalette.blushPink => const BackgroundPaletteColors(
            base:  Color(0xFFFBF2F1),
            tone1: Color(0xFFF6D9D3),
            tone2: Color(0xFFFCEAE6),
            tone3: Color(0xFFF0C9C2),
          ),
        BackgroundPalette.lavenderMist => const BackgroundPaletteColors(
            base:  Color(0xFFF6F3FB),
            tone1: Color(0xFFE3D9F2),
            tone2: Color(0xFFEFE9FA),
            tone3: Color(0xFFD9CCEC),
          ),
        BackgroundPalette.skyBlue => const BackgroundPaletteColors(
            base:  Color(0xFFF1F6FB),
            tone1: Color(0xFFD2E6F5),
            tone2: Color(0xFFE6F1FA),
            tone3: Color(0xFFBFDCF0),
          ),
        BackgroundPalette.peachSorbet => const BackgroundPaletteColors(
            base:  Color(0xFFFBF4EE),
            tone1: Color(0xFFF6DCC3),
            tone2: Color(0xFFFCEEDD),
            tone3: Color(0xFFF0CDA8),
          ),
        BackgroundPalette.sageWhisper => const BackgroundPaletteColors(
            base:  Color(0xFFF4F6F2),
            tone1: Color(0xFFDCE6D3),
            tone2: Color(0xFFECF1E7),
            tone3: Color(0xFFCBDBC0),
          ),
        BackgroundPalette.sandDune => const BackgroundPaletteColors(
            base:  Color(0xFFF8F1E8),
            tone1: Color(0xFFEAD2AE),
            tone2: Color(0xFFF3E4CB),
            tone3: Color(0xFFDEC093),
          ),
      };
}
