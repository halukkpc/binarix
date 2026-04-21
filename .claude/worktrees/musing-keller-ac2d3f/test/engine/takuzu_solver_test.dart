/// TakuzuBoard ve TakuzuSolver birim testleri.
///
/// Koşturma: `flutter test test/engine/takuzu_solver_test.dart --reporter=expanded`
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:binarix/engine/takuzu_board.dart';
import 'package:binarix/engine/takuzu_solver.dart';

/// Satır listesinden (örn. ['0110', '100.']) TakuzuBoard oluşturur.
/// '.' → boş hücre, '0'/'1' → ilgili değer.
TakuzuBoard _boardFrom(List<String> rows) {
  final size = rows.length;
  final board = TakuzuBoard(size);
  for (int r = 0; r < size; r++) {
    for (int c = 0; c < rows[r].length; c++) {
      final ch = rows[r][c];
      if (ch != '.') board.set(r, c, int.parse(ch));
    }
  }
  return board;
}

void main() {
  // ═══════════════════════════════════════════════════════════════════════
  // TakuzuBoard testleri
  // ═══════════════════════════════════════════════════════════════════════

  group('TakuzuBoard', () {
    // ── Temel operasyonlar ─────────────────────────────────────────────

    group('temel operasyonlar', () {
      test('boş 4×4 tahta: tüm hücreler -1 döndürmeli', () {
        final b = TakuzuBoard(4);
        for (int r = 0; r < 4; r++) {
          for (int c = 0; c < 4; c++) {
            expect(b.get(r, c), equals(-1), reason: 'Hücre ($r,$c) boş olmalı');
          }
        }
      });

      test('set(r,c,0) ve set(r,c,1) doğru değeri saklamalı', () {
        final b = TakuzuBoard(4);
        b.set(1, 3, 0);
        expect(b.get(1, 3), equals(0));
        b.set(1, 3, 1);
        expect(b.get(1, 3), equals(1));
      });

      test('clear(r,c) sonrası hücre -1 döndürmeli', () {
        final b = TakuzuBoard(4);
        b.set(2, 2, 1);
        b.clear(2, 2);
        expect(b.get(2, 2), equals(-1));
      });

      test('rowOnesCount ve rowFilledCount doğru saymalı', () {
        final b = TakuzuBoard(4);
        // Satır 0: 1 0 1 (3 dolu, 2 ones)
        b.set(0, 0, 1); b.set(0, 1, 0); b.set(0, 2, 1);
        expect(b.rowOnesCount(0), equals(2));
        expect(b.rowFilledCount(0), equals(3));
      });

      test('colOnesCount ve colFilledCount doğru saymalı', () {
        final b = TakuzuBoard(4);
        // Sütun 2: 1 1 0 (3 dolu, 2 ones)
        b.set(0, 2, 1); b.set(1, 2, 1); b.set(2, 2, 0);
        expect(b.colOnesCount(2), equals(2));
        expect(b.colFilledCount(2), equals(3));
      });

      test('isFull: tüm hücreler doluysa true döndürmeli', () {
        final b = _boardFrom(['0110', '1001', '0101', '1010']);
        expect(b.isFull, isTrue);
        expect(TakuzuBoard(4).isFull, isFalse);
      });
    });

    // ── K1: Triple kuralı ──────────────────────────────────────────────

    group('K1 — triple kuralı', () {
      test('satırda üç ardışık 1 → rowHasTriple=true', () {
        final b = TakuzuBoard(4);
        b.set(0, 0, 1); b.set(0, 1, 1); b.set(0, 2, 1);
        expect(b.rowHasTriple(0), isTrue);
      });

      test('satırda üç ardışık 0 → rowHasTriple=true', () {
        final b = TakuzuBoard(4);
        b.set(0, 1, 0); b.set(0, 2, 0); b.set(0, 3, 0);
        expect(b.rowHasTriple(0), isTrue);
      });

      test('sütunda üç ardışık 1 → colHasTriple=true', () {
        final b = TakuzuBoard(4);
        b.set(0, 1, 1); b.set(1, 1, 1); b.set(2, 1, 1);
        expect(b.colHasTriple(1), isTrue);
      });

      test('sütunda üç ardışık 0 → colHasTriple=true', () {
        final b = TakuzuBoard(4);
        b.set(1, 0, 0); b.set(2, 0, 0); b.set(3, 0, 0);
        expect(b.colHasTriple(0), isTrue);
      });

      test('iki ardışık aynı değer triple sayılmamalı', () {
        final b = TakuzuBoard(4);
        b.set(0, 0, 1); b.set(0, 1, 1);
        expect(b.rowHasTriple(0), isFalse);
      });

      test('ardışık olmayan aynı değerler triple sayılmamalı', () {
        final b = TakuzuBoard(4);
        b.set(0, 0, 1); b.set(0, 2, 1); // boşlukla ayrılmış
        expect(b.rowHasTriple(0), isFalse);
      });
    });

    // ── K2: Denge kuralı ───────────────────────────────────────────────

    group('K2 — denge kuralı', () {
      test('tam dolu dengeli satır rowBalanced=true döndürmeli', () {
        final b = TakuzuBoard(4);
        b.set(0, 0, 0); b.set(0, 1, 1); b.set(0, 2, 0); b.set(0, 3, 1);
        expect(b.rowBalanced(0), isTrue);
      });

      test('dengesiz tam dolu satır rowBalanced=false döndürmeli', () {
        final b = TakuzuBoard(4);
        b.set(0, 0, 1); b.set(0, 1, 1); b.set(0, 2, 1); b.set(0, 3, 0);
        expect(b.rowBalanced(0), isFalse);
      });

      test('eksik hücreli satır henüz kontrol edilmemeli (true)', () {
        final b = TakuzuBoard(4);
        b.set(0, 0, 1); b.set(0, 1, 1); // yalnızca 2 hücre dolu
        expect(b.rowBalanced(0), isTrue);
      });

      test('tam dolu dengeli sütun colBalanced=true döndürmeli', () {
        final b = TakuzuBoard(4);
        b.set(0, 0, 1); b.set(1, 0, 0); b.set(2, 0, 1); b.set(3, 0, 0);
        expect(b.colBalanced(0), isTrue);
      });

      test('dengesiz tam dolu sütun colBalanced=false döndürmeli', () {
        final b = TakuzuBoard(4);
        b.set(0, 0, 0); b.set(1, 0, 0); b.set(2, 0, 0); b.set(3, 0, 1);
        expect(b.colBalanced(0), isFalse);
      });
    });

    // ── K3: Benzersizlik kuralı ────────────────────────────────────────

    group('K3 — benzersizlik kuralı', () {
      test('iki aynı tam satır hasRowDuplicates=true döndürmeli', () {
        final b = TakuzuBoard(4);
        for (final r in [0, 1]) {
          b.set(r, 0, 0); b.set(r, 1, 1); b.set(r, 2, 0); b.set(r, 3, 1);
        }
        expect(b.hasRowDuplicates(), isTrue);
      });

      test('benzersiz satırlar hasRowDuplicates=false döndürmeli', () {
        final b = _boardFrom(['0110', '1001', '0101', '1010']);
        expect(b.hasRowDuplicates(), isFalse);
      });

      test('iki aynı tam sütun hasColDuplicates=true döndürmeli', () {
        final b = TakuzuBoard(4);
        for (final c in [0, 1]) {
          b.set(0, c, 0); b.set(1, c, 1); b.set(2, c, 0); b.set(3, c, 1);
        }
        expect(b.hasColDuplicates(), isTrue);
      });

      test('benzersiz sütunlar hasColDuplicates=false döndürmeli', () {
        final b = _boardFrom(['0110', '1001', '0101', '1010']);
        expect(b.hasColDuplicates(), isFalse);
      });

      test('eksik hücreli satırlar duplikat sayılmamalı', () {
        final b = TakuzuBoard(4);
        // Sadece iki hücre dolu — her iki satır da tam değil
        b.set(0, 0, 0); b.set(0, 1, 1);
        b.set(1, 0, 0); b.set(1, 1, 1);
        expect(b.hasRowDuplicates(), isFalse);
      });
    });

    // ── isValid / isSolved ─────────────────────────────────────────────

    group('isValid / isSolved', () {
      test('bilinen geçerli 4×4: isValid=true, isFull=true, isSolved=true', () {
        final b = _boardFrom(['0110', '1001', '0101', '1010']);
        expect(b.isValid(), isTrue);
        expect(b.isFull, isTrue);
        expect(b.isSolved, isTrue);
      });

      test('K1 ihlalli tam tahta isValid=false döndürmeli', () {
        // Satır 0: 1 1 1 0 → triple ihlali
        final b = TakuzuBoard(4);
        b.set(0, 0, 1); b.set(0, 1, 1); b.set(0, 2, 1); b.set(0, 3, 0);
        b.set(1, 0, 0); b.set(1, 1, 0); b.set(1, 2, 0); b.set(1, 3, 1);
        b.set(2, 0, 0); b.set(2, 1, 1); b.set(2, 2, 1); b.set(2, 3, 0);
        b.set(3, 0, 1); b.set(3, 1, 0); b.set(3, 2, 0); b.set(3, 3, 1);
        expect(b.isValid(), isFalse);
      });

      test('boş tahta isSolved=false döndürmeli', () {
        expect(TakuzuBoard(4).isSolved, isFalse);
      });
    });

    // ── Derin kopya ────────────────────────────────────────────────────

    group('TakuzuBoard.from — derin kopya', () {
      test('kopya ile orijinal bağımsız olmalı', () {
        final original = TakuzuBoard(4);
        original.set(0, 0, 1);
        final copy = TakuzuBoard.from(original);
        copy.set(0, 0, 0);
        expect(original.get(0, 0), equals(1));
        expect(copy.get(0, 0), equals(0));
      });

      test('kopya, kaynak tahtanın tüm değerlerini taşımalı', () {
        final b = _boardFrom(['0110', '1001', '0101', '1010']);
        final copy = TakuzuBoard.from(b);
        for (int r = 0; r < 4; r++) {
          for (int c = 0; c < 4; c++) {
            expect(copy.get(r, c), equals(b.get(r, c)));
          }
        }
      });
    });
  });

  // ═══════════════════════════════════════════════════════════════════════
  // TakuzuSolver testleri
  // ═══════════════════════════════════════════════════════════════════════

  group('TakuzuSolver', () {
    late TakuzuSolver solver;
    setUp(() => solver = TakuzuSolver());

    test('bilinen tek çözümlü 4×4 bulmacayı çözmeli ve benzersiz olmalı', () {
      // Çözüm: 0 1 1 0 / 1 0 0 1 / 0 1 0 1 / 1 0 1 0
      final puzzle = _boardFrom(['.110', '100.', '0.01', '10.0']);
      final result = solver.solve(puzzle, uniqueOnly: true);

      expect(result.solvable, isTrue);
      expect(result.isUnique, isTrue);
      expect(result.solution, isNotNull);
      expect(result.solution!.isValid(), isTrue);
      expect(result.solution!.isFull, isTrue);
    });

    test('tam dolu geçerli tahta anında çözüm olarak döndürülmeli', () {
      final b = _boardFrom(['0110', '1001', '0101', '1010']);
      final result = solver.solve(b, uniqueOnly: true);
      expect(result.solvable, isTrue);
      expect(result.solution!.isSolved, isTrue);
    });

    test('K1 ihlalli başlangıç tahtası çözümsüz olmalı (solvable=false)', () {
      // Satır 0: 1 1 1 0 → üçlü ihlali; tüm tamamlamalar geçersiz
      final b = TakuzuBoard(4);
      b.set(0, 0, 1); b.set(0, 1, 1); b.set(0, 2, 1); b.set(0, 3, 0);
      final result = solver.solve(b, uniqueOnly: false);
      expect(result.solvable, isFalse);
    });

    test('boş 4×4 tahtada birden fazla çözüm var → isUnique=false', () {
      final result = solver.solve(TakuzuBoard(4), uniqueOnly: true);
      expect(result.isUnique, isFalse);
    });

    test('uniqueOnly=false boş 4×4 tahtada solvable=true, solution!=null', () {
      final result = solver.solve(TakuzuBoard(4), uniqueOnly: false);
      expect(result.solvable, isTrue);
      expect(result.solution, isNotNull);
      expect(result.solution!.isSolved, isTrue);
    });

    test('6×6 ipuçlu bulmaca çözülmeli', () {
      // Geçerli çözümden türetilmiş ipuçları:
      // 0 1 1 0 0 1 / 1 0 0 1 1 0 / 0 1 0 1 0 1
      // 1 0 1 0 1 0 / 0 1 1 0 1 0 / 1 0 0 1 0 1
      final puzzle = _boardFrom([
        '.1.0..',
        '1..1..',
        '0....1',
        '1....0',
        '..1...',
        '1....1',
      ]);

      final result = solver.solve(puzzle, uniqueOnly: false);
      expect(result.solvable, isTrue);
      expect(result.solution!.isSolved, isTrue);
    });

    test('iterations > 0 raporlanmalı', () {
      final result = solver.solve(TakuzuBoard(4), uniqueOnly: false);
      expect(result.iterations, greaterThan(0));
    });

    test('solver aynı nesneyle art arda çağrılabilmeli (internal state reset)', () {
      final puzzle = _boardFrom(['.110', '100.', '0.01', '10.0']);
      final r1 = solver.solve(puzzle, uniqueOnly: true);
      final r2 = solver.solve(puzzle, uniqueOnly: true);
      expect(r1.solvable, isTrue);
      expect(r2.solvable, isTrue);
      // Deterministik solver aynı çözümü üretmeli
      for (int r = 0; r < 4; r++) {
        expect(r1.solution!.rowBits(r), equals(r2.solution!.rowBits(r)));
      }
    });

    test('hitIterationLimit: küçük tahta için limit aşılmamalı', () {
      final puzzle = _boardFrom(['.110', '100.', '0.01', '10.0']);
      final result = solver.solve(puzzle, uniqueOnly: true);
      expect(result.hitIterationLimit, isFalse);
    });
  });
}
