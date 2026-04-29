/// Generator Performans Testi
///
/// Her ızgara boyutu × zorluk seviyesi kombinasyonu için üretim süresini ölçer.
/// Başarı kriteri: hiçbir kombinasyonun ortalaması belirlenen eşiği aşmamalı.
///
/// Bu test performans regresyonlarını erken yakalar; birim doğruluk testlerinin
/// yerine geçmez.
///
/// Koşturma: `flutter test test/engine/generator_performance_test.dart --reporter=expanded`
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:binarix/engine/takuzu_generator.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';

/// Her kombinasyondan üretilecek örnek sayısı.
/// Az sayıda örnek: ısınma süresini ortalamayla azalt.
const kSamples = 3;

/// Boyuta ve zorluğa göre izin verilen maksimum ortalama üretim süresi (ms).
int _limitMs(int size, TakuzuDifficulty d) {
  // Expert/hard daha çok hesaplama gerektirir; büyük tahta = daha yavaş.
  final base = switch (size) {
    <= 6  =>  500,
    8     => 1000,
    10    => 2000,
    12    => 4000,
    _     => 8000, // 14×14
  };
  final multiplier = switch (d) {
    TakuzuDifficulty.easy   => 1.0,
    TakuzuDifficulty.medium => 1.2,
    TakuzuDifficulty.hard   => 1.5,
    TakuzuDifficulty.expert => 2.0,
  };
  return (base * multiplier).ceil();
}

void main() {
  final sizes        = [6, 8, 10, 12, 14];
  const difficulties = TakuzuDifficulty.values;
  final generator    = TakuzuGenerator();

  group('TakuzuGenerator — Performans (üretim süresi)', () {
    for (final size in sizes) {
      for (final difficulty in difficulties) {
        final limitMs = _limitMs(size, difficulty);
        final label   = '$size×$size / ${difficulty.name}  (limit: ${limitMs}ms)';

        test(label, () {
          final durations = <int>[];

          for (int i = 0; i < kSamples; i++) {
            final sw = Stopwatch()..start();
            final result = generator.generate(size: size, difficulty: difficulty);
            sw.stop();

            expect(result, isNotNull,
                reason: '$label: generate() null döndü (örnek ${i + 1})');
            durations.add(sw.elapsedMilliseconds);
          }

          final avg = durations.reduce((a, b) => a + b) ~/ durations.length;
          final max = durations.reduce((a, b) => a > b ? a : b);

          addTearDown(() {
            printOnFailure(
              '$label → ort: ${avg}ms  max: ${max}ms  '
              'örnekler: ${durations.join(', ')}ms',
            );
          });

          expect(avg, lessThanOrEqualTo(limitMs),
              reason: '$label: ortalama ${avg}ms > limit ${limitMs}ms');
        });
      }
    }
  });
}
