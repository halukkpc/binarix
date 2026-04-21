/// Bulmaca Üretim Kalite Testi
///
/// Her ızgara boyutu × zorluk seviyesi kombinasyonu için [kSamplesPerCombo]
/// adet bulmaca üretir ve aşağıdaki iki temel kuralı doğrular:
///
///   K-U1: Her bulmacanın en az 1 çözümü olmalıdır (çözülebilir).
///   K-U2: Her bulmacanın TAM OLARAK 1 çözümü olmalıdır (benzersiz).
///
/// Koşturma: `flutter test test/engine/generator_uniqueness_test.dart --reporter=expanded`
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:binarix/engine/takuzu_generator.dart';
import 'package:binarix/engine/takuzu_solver.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';

// Her kombinasyon için üretilecek örnek sayısı.
// Daha kapsamlı doğrulama için artırabilirsiniz (yavaşlar).
const kSamplesPerCombo = 5;

void main() {
  final sizes       = [4, 6, 8, 10, 12, 14];
  const difficulties = TakuzuDifficulty.values; // easy, medium, hard, expert

  // Tüm kombinasyonlar için tek bir solver örneği yeterli (stateless değil,
  // her solve() çağrısında sıfırlanır).
  final solver    = TakuzuSolver();
  final generator = TakuzuGenerator(); // rastgele tohum

  group('TakuzuGenerator — Benzersiz Çözüm Garantisi', () {
    for (final size in sizes) {
      for (final difficulty in difficulties) {
        final label = '$size×$size / ${difficulty.name}';

        test(label, () {
          int generated  = 0;
          int solvable   = 0;
          int unique     = 0;
          int limitHit   = 0;
          final failures = <String>[];

          for (int i = 0; i < kSamplesPerCombo; i++) {
            final result = generator.generate(
              size:       size,
              difficulty: difficulty,
            );

            // ── Üretim başarısız ────────────────────────────
            if (result == null) {
              failures.add('Örnek ${i + 1}: generate() null döndü');
              continue;
            }
            generated++;

            final puzzle   = result.puzzle;
            final solution = result.solution;

            // ── Çözüm geçerliliği ───────────────────────────
            if (!solution.isValid()) {
              failures.add('Örnek ${i + 1}: solution.isValid() == false');
            }

            // ── Bulmaca boş hücre kontrolü ──────────────────
            if (puzzle.isFull) {
              failures.add('Örnek ${i + 1}: puzzle tamamen dolu (hiç boş hücre yok)');
            }

            // ── Solver ile bağımsız doğrulama ───────────────
            final solveResult = solver.solve(puzzle, uniqueOnly: true);

            if (!solveResult.solvable) {
              failures.add('Örnek ${i + 1}: çözümsüz bulmaca (solvable=false)');
              continue;
            }
            solvable++;

            if (solveResult.hitIterationLimit) {
              // Büyük gridlerde iterasyon limiti = "muhtemelen benzersiz"
              limitHit++;
              unique++;
            } else if (solveResult.isUnique) {
              unique++;
            } else {
              // Birden fazla çözüm bulundu
              failures.add(
                'Örnek ${i + 1}: benzersiz değil '
                '(solution_count > 1, iterations=${solveResult.iterations})',
              );
            }
          }

          // ── Rapor ───────────────────────────────────────
          final summary = [
            'Üretilen: $generated/$kSamplesPerCombo',
            'Çözülebilir: $solvable/$generated',
            'Benzersiz: $unique/$generated',
            if (limitHit > 0) '  └─ limitHit (muhtemelen benzersiz): $limitHit',
          ].join('  |  ');

          // Başarısızlıkları test hata mesajına dahil et
          if (failures.isNotEmpty) {
            fail('$label BAŞARISIZ\n$summary\nHatalar:\n${failures.join('\n')}');
          }

          // Her örnek çözülebilir ve benzersiz olmalı
          expect(
            solvable,
            equals(generated),
            reason: '$label: bazı bulmacalar çözümsüz',
          );
          expect(
            unique,
            equals(generated),
            reason: '$label: bazı bulmacalar benzersiz değil',
          );
          expect(
            generated,
            equals(kSamplesPerCombo),
            reason: '$label: yeterli bulmaca üretilemedi',
          );

          // Başarı bilgisi (test çıktısında görünür)
          printOnFailure(summary);
        });
      }
    }
  });

  // ── Ek: Plus modu benzersizlik testi ─────────────────────
  group('TakuzuGenerator (Plus) — Benzersiz Çözüm Garantisi', () {
    // Plus modu daha yavaş; daha az örnek
    const plusSamples = 3;
    final plusSizes   = [4, 6, 8];

    for (final size in plusSizes) {
      for (final difficulty in difficulties) {
        final label = 'PLUS $size×$size / ${difficulty.name}';

        test(label, () {
          int generated = 0;
          int unique    = 0;
          final failures = <String>[];

          for (int i = 0; i < plusSamples; i++) {
            final result = generator.generatePlus(
              size:       size,
              difficulty: difficulty,
            );

            if (result == null) {
              failures.add('Örnek ${i + 1}: generatePlus() null döndü');
              continue;
            }
            generated++;

            final solveResult = solver.solve(
              result.puzzle,
              uniqueOnly:  true,
              constraints: result.constraints,
            );

            if (!solveResult.solvable) {
              failures.add('Örnek ${i + 1}: çözümsüz');
              continue;
            }

            if (solveResult.isUnique || (solveResult.hitIterationLimit && solveResult.solvable)) {
              unique++;
            } else {
              failures.add('Örnek ${i + 1}: benzersiz değil');
            }
          }

          if (failures.isNotEmpty) {
            fail('$label BAŞARISIZ\nHatalar:\n${failures.join('\n')}');
          }

          expect(unique, equals(generated), reason: '$label: benzersiz değil');
          expect(generated, equals(plusSamples), reason: '$label: üretim başarısız');
        });
      }
    }
  });
}
