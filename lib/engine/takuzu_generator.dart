import 'dart:math';

import 'package:binarix/engine/hint_engine.dart';
import 'package:binarix/engine/plus_constraints.dart';
import 'package:binarix/engine/takuzu_board.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/engine/takuzu_solver.dart';

class TakuzuGenerator {
  final Random _rng;
  final TakuzuSolver _solver;
  final Map<int, TakuzuBoard> _seedCache = {};

  // Büyük boyutlar için garantili başlangıç şablonları (Seeds)
  static const Map<int, List<String>> _templates = {
    10: [
      "0110011001", "1001100110", "0101100110", "1010011001", "1100101001",
      "0011010110", "0110101001", "1001010110", "0110100110", "1001011001"
    ],
    12: [
      "011010100110", "100101011001", "010110011001", "101001100110",
      "011001101010", "100110010101", "110010100101", "001101011010",
      "110010011001", "001101100110", "101001101001", "010110010110"
    ],
    14: [
      "10011001101001", "00110011001101", "11001100110010", "11001101010010",
      "00110010101101", "11001010110010", "00101101001101", "00110100101011",
      "11001010110100", "00110101001011", "11010110010100", "11001001101010",
      "00110011010101", "01100110010110"
    ],
  };

  TakuzuGenerator({int? seed})
      : _rng = Random(seed ?? DateTime.now().millisecondsSinceEpoch),
        _solver = TakuzuSolver();

  // ------------------------------------------------------------------
  // Ana metod
  // ------------------------------------------------------------------
  ({TakuzuBoard puzzle, TakuzuBoard solution})? generate({
    required int size,
    required TakuzuDifficulty difficulty,
  }) {
    // 1. Seed çözümü al veya üret
    final solution = _getSeedSolution(size);
    if (solution == null || !solution.isValid()) return null;

    // 2. Agresif shuffle denemeleri ile benzersiz bir bulmaca türet
    final maxShuffleAttempts = size >= 10 ? 30 : 15;
    for (int i = 0; i < maxShuffleAttempts; i++) {
      final shuffled = _simpleShuffle(solution);
      final puzzle   = _simpleMask(shuffled, difficulty, size);
      if (puzzle != null && puzzle.isValid() &&
          _withinLogicCeiling(puzzle, shuffled, difficulty, size)) {
        return (puzzle: puzzle, solution: shuffled);
      }
    }

    return null;
  }

  /// Bulmacayı zorluk kısıtlarıyla karşılaştırır:
  ///   K-L1 (tüm seviyeler): mantıkla çözülemiyor → reddet (fallback = ipucu yok).
  ///   K-L2 (Easy/Medium):   belirlenen tavan seviyesini aşıyor → reddet.
  bool _withinLogicCeiling(
    TakuzuBoard puzzle,
    TakuzuBoard solution,
    TakuzuDifficulty difficulty,
    int size,
  ) {
    final ceiling = switch (difficulty) {
      TakuzuDifficulty.easy   => HintEngineLevel.quota,
      TakuzuDifficulty.medium => HintEngineLevel.constant,
      _                       => null, // Hard/Expert: tavan kısıtı yok
    };

    final puzzleFlat   = List.generate(size * size, (i) => puzzle.get(i ~/ size, i % size));
    final solutionFlat = List.generate(size * size, (i) => solution.get(i ~/ size, i % size));
    final analysis     = analyzeLogicDepth(puzzleFlat, solutionFlat, size);

    // K-L1: tüm zorluklar için — fallback gerektiriyorsa ipucu sistemi çalışmaz.
    if (!analysis.solvable) return false;

    // K-L2: Easy/Medium için ek tavan kontrolü.
    if (ceiling != null) {
      return analysis.levelsUsed.every((l) => l.index <= ceiling.index);
    }
    return true;
  }

  // ------------------------------------------------------------------
  // Seed üretimi (SADECE BİR KERE)
  // ------------------------------------------------------------------
  TakuzuBoard? _getSeedSolution(int size) {
    if (_seedCache.containsKey(size)) {
      return TakuzuBoard.from(_seedCache[size]!);
    }
    
    // Şablon varsa (10, 12, 14), doğrudan onu kullan
    if (_templates.containsKey(size)) {
      final board = TakuzuBoard(size);
      final templateRows = _templates[size]!;
      for (int r = 0; r < templateRows.length; r++) {
        final rowStr = templateRows[r].trim();
        for (int c = 0; c < size; c++) {
          board.set(r, c, int.parse(rowStr[c]));
        }
      }
      if (board.isValid() && _isFull(board)) {
        _seedCache[size] = TakuzuBoard.from(board);
        return board;
      }
    }

    // Küçük boyutlar için (4, 6, 8) hala backtracking hızlıdır
    // Büyük tahtalarda (10+) geçerli bir dizilim bulmak daha zordur, deneme sayısını artıralım
    final maxAttempts = 10;
    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      final board = TakuzuBoard(size);
      if (_simpleFill(board, 0, 0)) {
         _seedCache[size] = TakuzuBoard.from(board);
        return board;
      }
    }
    
    // Hata durumunda alternatif basit board döndür
    return _getAlternateSeed(size);
  }
  
  TakuzuBoard? _getAlternateSeed(int size) {
    // Esnek strateji: Boş board yerine rastgele kısıtlamalar ekleyip çözücüye bırakıyoruz.
    // Deneme sayısını 10'dan 20'ye çıkarıyoruz.
    for (int attempt = 0; attempt < 20; attempt++) {
      final board = TakuzuBoard(size);
      
      // Rastgele ipucu miktarını dinamik yapalım.
      // Çok fazla ipucu çelişki yaratır, çok azı solver'ın aynı yere takılmasına neden olur.
      final targetHints = size + _rng.nextInt(size); 
      int hints = 0;
      while (hints < size) {
        final r = _rng.nextInt(size);
        final c = _rng.nextInt(size);
        if (board.get(r, c) == -1) {
          final val = _rng.nextInt(2);
          board.set(r, c, val);
          if (board.isValid()) {
            hints++;
          } else {
            board.clear(r, c);
          }
        }
      }

      final result = _solver.solve(board, uniqueOnly: false);
      if (result.solvable && result.solution != null && result.solution!.isValid()) {
        return result.solution!;
      }
    }
    
    // Son çare: Temiz bir board ile solver'ı çalıştır
    final fallbackResult = _solver.solve(TakuzuBoard(size), uniqueOnly: false);
    if (fallbackResult.solvable && fallbackResult.solution != null) return fallbackResult.solution;

    return null; 
  }

  bool _isFull(TakuzuBoard board) {
    for (int r = 0; r < board.size; r++) {
      if (board.rowFilledCount(r) != board.size) return false;
    }
    return true;
  }
  
  bool _simpleFill(TakuzuBoard board, int row, int col) {
    if (row == board.size) return true;

    // Her hücre için 0 mı 1 mi önce deneneceğini rastgele seç
    final options = _rng.nextBool() ? [0, 1] : [1, 0];

    for (final v in options) {
      board.set(row, col, v);

      // Triple kontrolü (K1)
      if (board.rowHasTriple(row) || board.colHasTriple(col)) {
        board.clear(row, col);
        continue;
      }

      // Denge kontrolü (K2)
      final half = board.size ~/ 2;
      final rowOnes = board.rowOnesCount(row);
      final rowFilled = board.rowFilledCount(row);
      if (rowOnes > half || (rowFilled - rowOnes) > half) {
        board.clear(row, col);
        continue;
      }
      final colOnes = board.colOnesCount(col);
      final colFilled = board.colFilledCount(col);
      if (colOnes > half || (colFilled - colOnes) > half) {
        board.clear(row, col);
        continue;
      }

      // Benzersizlik kontrolü (K3) - Sadece ilgili satır veya sütun dolduğunda kontrol et
      if (col == board.size - 1 && board.hasRowDuplicates()) {
        board.clear(row, col);
        continue;
      }
      if (row == board.size - 1 && board.hasColDuplicates()) {
        board.clear(row, col);
        continue;
      }

      final nextRow = col + 1 == board.size ? row + 1 : row;
      final nextCol = (col + 1) % board.size;

      if (_simpleFill(board, nextRow, nextCol)) return true;
      board.clear(row, col);
    }
    return false;
  }

  // ------------------------------------------------------------------
  // Basit karıştırma (SADECE 3 işlem)
  // ------------------------------------------------------------------
  TakuzuBoard _simpleShuffle(TakuzuBoard base) {
    var board = TakuzuBoard.from(base);
    final size = board.size;

    // 1. Transpoze (Matrisin devri) - Her zaman geçerlidir ve yapıyı tamamen değiştirir
    if (_rng.nextBool()) {
      _transpose(board);
    }

    // 2. Rastgele satır takası (Herhangi iki satır)
    for (int i = 0; i < size * 2; i++) {
      final r1 = _rng.nextInt(size);
      final r2 = _rng.nextInt(size);
      if (r1 == r2) continue;

      _swapRows(board, r1, r2);
      if (!board.isValid()) _swapRows(board, r1, r2); // Geçersizse geri al
    }

    // 3. Rastgele sütun takası (Herhangi iki sütun)
    for (int i = 0; i < size * 2; i++) {
      final c1 = _rng.nextInt(size);
      final c2 = _rng.nextInt(size);
      if (c1 == c2) continue;

      _swapCols(board, c1, c2);
      if (!board.isValid()) _swapCols(board, c1, c2);
    }

    // 4. Rastgele değer tersleme (0<->1)
    if (_rng.nextBool()) {
      _invertValues(board);
    }

    return board;
  }

  void _transpose(TakuzuBoard board) {
    final size = board.size;
    final temp = List.generate(size, (r) => List.generate(size, (c) => board.get(r, c)));
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        board.set(r, c, temp[c][r]);
      }
    }
  }

  void _swapRows(TakuzuBoard board, int r1, int r2) {
    for (int c = 0; c < board.size; c++) {
      final v1 = board.get(r1, c);
      final v2 = board.get(r2, c);
      
      if (v2 == -1) board.clear(r1, c); else board.set(r1, c, v2);
      if (v1 == -1) board.clear(r2, c); else board.set(r2, c, v1);
    }
  }
  
  void _swapCols(TakuzuBoard board, int c1, int c2) {
    for (int r = 0; r < board.size; r++) {
      final v1 = board.get(r, c1);
      final v2 = board.get(r, c2);

      if (v2 == -1) board.clear(r, c1); else board.set(r, c1, v2);
      if (v1 == -1) board.clear(r, c2); else board.set(r, c2, v1);
    }
  }
  
  void _invertValues(TakuzuBoard board) {
    for (int r = 0; r < board.size; r++) {
      for (int c = 0; c < board.size; c++) {
        final v = board.get(r, c);
        if (v != -1) board.set(r, c, v == 1 ? 0 : 1);
      }
    }
  }

  // ------------------------------------------------------------------
  // Basit hücre gizleme (SADECE rastgele)
  // ------------------------------------------------------------------
  TakuzuBoard? _simpleMask(TakuzuBoard solution, TakuzuDifficulty difficulty, int size) {
    final baseEmptyRatio = _getSafeEmptyRatio(difficulty, size);
    final totalCells = size * size;

    final maxAttempts = size >= 12 ? 10 : 20;

    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      // Her denemede biraz daha kolaylaştır (boşluk oranını azalt)
      double currentRatio = baseEmptyRatio - (attempt * 0.02);
      if (currentRatio < 0.1) currentRatio = 0.1;

      final targetToClear = (totalCells * currentRatio).round();
      final puzzle = TakuzuBoard.from(solution);
      final positions = List.generate(totalCells, (i) => (i ~/ size, i % size))..shuffle(_rng);
      
      int cleared = 0;
      
      for (int i = 0; i < totalCells && cleared < targetToClear; i++) {
        final (r, c) = positions[i];
        final prevVal = puzzle.get(r, c);
        puzzle.clear(r, c);
        
        // Hız Optimizasyonu: Büyük tahtalarda tahta hala çok doluyken 
        // benzersizliğin bozulma ihtimali düşüktür. Her adımı kontrol etmek yerine seyreltiyoruz.
        if (size >= 12 && cleared < (targetToClear * 0.4) && i % 3 != 0) {
          cleared++;
          continue;
        }

        final res = _solver.solve(puzzle, uniqueOnly: true);
        if (res.isUnique) {
          cleared++;
        } else {
          puzzle.set(r, c, prevVal);
        }
      }

      if (cleared >= targetToClear * 0.7) return puzzle;
    }

    return null;
  }
  
  double _getSafeEmptyRatio(TakuzuDifficulty difficulty, int size) {
    if (size >= 12) {
      switch (difficulty) {
        case TakuzuDifficulty.easy: return 0.20;
        case TakuzuDifficulty.medium: return 0.28;
        case TakuzuDifficulty.hard: return 0.35;
        case TakuzuDifficulty.expert: return 0.42;
      }
    }
    if (size >= 10) {
      switch (difficulty) {
        case TakuzuDifficulty.easy: return 0.25;
        case TakuzuDifficulty.medium: return 0.35;
        case TakuzuDifficulty.hard: return 0.45;
        case TakuzuDifficulty.expert: return 0.50;
      }
    }
    if (size >= 8) {
      switch (difficulty) {
        case TakuzuDifficulty.easy: return 0.30;
        case TakuzuDifficulty.medium: return 0.40;
        case TakuzuDifficulty.hard: return 0.50;
        case TakuzuDifficulty.expert: return 0.55;
      }
    }
    
    // Küçük boyutlar (4x4, 6x6)
    switch (difficulty) {
      case TakuzuDifficulty.easy: return 0.30;
      case TakuzuDifficulty.medium: return 0.40;
      case TakuzuDifficulty.hard: return 0.50;
      case TakuzuDifficulty.expert: return 0.60;
    }
  }

  // ------------------------------------------------------------------
  // Plus modu
  // ------------------------------------------------------------------
  ({TakuzuBoard puzzle, TakuzuBoard solution, PlusConstraints constraints})?
      generatePlus({
    required int size,
    required TakuzuDifficulty difficulty,
  }) {
    final normal = generate(size: size, difficulty: difficulty);
    if (normal == null) return null;

    final solution = normal.solution;

    // Zorluk seviyesine göre constraint oranı
    final double ratio = switch (difficulty) {
      TakuzuDifficulty.easy   => 0.40,
      TakuzuDifficulty.medium => 0.30,
      TakuzuDifficulty.hard   => 0.25,
      TakuzuDifficulty.expert => 0.20,
    };

    // Tüm bitişik hücre çiftlerinden constraint listesi oluştur
    final allConstraints = <PlusConstraint>[];

    // Yatay çiftler
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size - 1; c++) {
        final v1 = solution.get(r, c);
        final v2 = solution.get(r, c + 1);
        allConstraints.add(PlusConstraint(
          row1: r, col1: c, row2: r, col2: c + 1,
          type: v1 == v2 ? ConstraintType.equal : ConstraintType.different,
        ));
      }
    }

    // Dikey çiftler
    for (int r = 0; r < size - 1; r++) {
      for (int c = 0; c < size; c++) {
        final v1 = solution.get(r, c);
        final v2 = solution.get(r + 1, c);
        allConstraints.add(PlusConstraint(
          row1: r, col1: c, row2: r + 1, col2: c,
          type: v1 == v2 ? ConstraintType.equal : ConstraintType.different,
        ));
      }
    }

    // Karıştır ve orana göre dilimle
    allConstraints.shuffle(_rng);
    final int count = (allConstraints.length * ratio).round();
    final selected = allConstraints.sublist(0, count);

    return (
      puzzle: normal.puzzle,
      solution: solution,
      constraints: PlusConstraints(selected),
    );
  }
}