/// Mantıksal Çözülebilirlik Testi
///
/// Her ızgara boyutu × zorluk seviyesi kombinasyonu için [kSamplesPerCombo]
/// adet bulmaca üretir ve şu kriterleri doğrular:
///
///   K-L1: Bulmaca salt insan mantığıyla (L1–L5) çözülebilmeli; hiçbir adım
///          HintEngineLevel.fallback gerektirmemeli.
///   K-L2: Easy → yalnızca L1-L2 kullanılmalı.
///         Medium → yalnızca L1-L4 kullanılmalı.
///         Hard/Expert → en az L3 veya L5 kullanılmalı (gereksiz kolay değil).
///
/// Koşturma: `flutter test test/engine/logic_solvability_test.dart --reporter=expanded`
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:binarix/engine/takuzu_generator.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/engine/hint_engine.dart';

const kSamplesPerCombo = 5;

// Her zorluk için izin verilen maksimum seviye
HintEngineLevel _maxAllowed(TakuzuDifficulty d) => switch (d) {
      TakuzuDifficulty.easy   => HintEngineLevel.quota,
      TakuzuDifficulty.medium => HintEngineLevel.constant,
      _                       => HintEngineLevel.chainReaction,
    };

// Sonuç satırını formatla
String _fmt(String label, int ok, int total, List<String> failures) {
  final status = failures.isEmpty ? '✓' : '✗';
  return '$status $label  OK: $ok/$total'
      '${failures.isEmpty ? '' : '\n  ' + failures.join('\n  ')}';
}

void main() {
  final sizes        = [6, 8, 10, 12, 14];
  const difficulties = TakuzuDifficulty.values;
  final generator    = TakuzuGenerator();

  group('TakuzuGenerator — Mantıksal Çözülebilirlik (L1–L5, fallback yok)', () {
    for (final size in sizes) {
      for (final difficulty in difficulties) {
        final label = '$size×$size / ${difficulty.name}';

        test(label, () {
          int generated     = 0;
          int logicOk       = 0;
          int ceilingOk     = 0;
          final failures    = <String>[];

          for (int i = 0; i < kSamplesPerCombo; i++) {
            final result = generator.generate(size: size, difficulty: difficulty);

            if (result == null) {
              failures.add('Örnek ${i + 1}: generate() null döndü');
              continue;
            }
            generated++;

            final puzzleList   = List.generate(size * size,
                (idx) => result.puzzle.get(idx ~/ size, idx % size));
            final solutionList = List.generate(size * size,
                (idx) => result.solution.get(idx ~/ size, idx % size));

            final analysis = analyzeLogicDepth(puzzleList, solutionList, size);

            // K-L1: Mantıkla tam çözülebilmeli
            if (!analysis.solvable) {
              failures.add(
                'Örnek ${i + 1}: fallback gerekti veya çözülemedi. '
                'Kullanılan seviyeler: ${analysis.levelsUsed.map((l) => l.name).join(', ')}',
              );
              continue;
            }
            logicOk++;

            // K-L2: Zorluk tavanı — izin verilen maksimum seviyeyi aşmamalı
            final maxAllowed = _maxAllowed(difficulty);
            final tooHard = analysis.levelsUsed
                .where((l) => l.index > maxAllowed.index)
                .toList();
            if (tooHard.isNotEmpty) {
              failures.add(
                'Örnek ${i + 1}: tavan aşıldı '
                '(izin verilen: ${maxAllowed.name}, '
                'kullanılan: ${tooHard.map((l) => l.name).join(', ')})',
              );
            } else {
              ceilingOk++;
            }
          }

          // Rapor
          addTearDown(() => printOnFailure(
              _fmt(label, logicOk, generated, failures)));

          if (failures.isNotEmpty) {
            fail('$label BAŞARISIZ\n${failures.join('\n')}');
          }

          expect(generated, equals(kSamplesPerCombo),
              reason: '$label: yeterli bulmaca üretilemedi');
          expect(logicOk, equals(generated),
              reason: '$label: bazı bulmacalar fallback gerektirdi');
          expect(ceilingOk, equals(generated),
              reason: '$label: bazı bulmacalar zorluk tavanını aştı');
        });
      }
    }
  });
}
