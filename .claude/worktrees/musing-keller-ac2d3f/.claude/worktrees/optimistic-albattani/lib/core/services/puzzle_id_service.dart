import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';

class PuzzleIdParams {
  final int gridSize;
  final TakuzuDifficulty difficulty;
  final GameMode gameMode;
  final int seed;

  const PuzzleIdParams({
    required this.gridSize,
    required this.difficulty,
    required this.gameMode,
    required this.seed,
  });
}

/// Bulmaca parametrelerini insan-okunabilir bir ID string'ine dönüştürür.
///
/// Format: BX-{size}-{diffChar}-{modeChar}-{seedBase36}
/// Örnek:  BX-6-H-C-2CRPQ7KS
class PuzzleIdService {
  static const _prefix = 'BX';
  static const _validSizes = {4, 6, 8, 10, 12, 14};

  static const _diffToChar = {
    TakuzuDifficulty.easy:   'E',
    TakuzuDifficulty.medium: 'M',
    TakuzuDifficulty.hard:   'H',
    TakuzuDifficulty.expert: 'X',
  };

  static const _charToDiff = {
    'E': TakuzuDifficulty.easy,
    'M': TakuzuDifficulty.medium,
    'H': TakuzuDifficulty.hard,
    'X': TakuzuDifficulty.expert,
  };

  static const _modeToChar = {
    GameMode.classic: 'C',
    GameMode.plus:    'P',
  };

  static const _charToMode = {
    'C': GameMode.classic,
    'P': GameMode.plus,
  };

  String encode({
    required int gridSize,
    required TakuzuDifficulty difficulty,
    required GameMode gameMode,
    required int seed,
  }) {
    final diff = _diffToChar[difficulty]!;
    final mode = _modeToChar[gameMode]!;
    final seedStr = seed.toRadixString(36).toUpperCase();
    return '$_prefix-$gridSize-$diff-$mode-$seedStr';
  }

  PuzzleIdParams? decode(String rawId) {
    final id = rawId.trim().toUpperCase();

    if (!id.startsWith('$_prefix-')) return null;

    final parts = id.split('-');
    // Format: BX - size - diff - mode - seed  → 5 parça
    if (parts.length != 5) return null;

    final size = int.tryParse(parts[1]);
    if (size == null || !_validSizes.contains(size)) return null;

    final difficulty = _charToDiff[parts[2]];
    if (difficulty == null) return null;

    final gameMode = _charToMode[parts[3]];
    if (gameMode == null) return null;

    final seed = int.tryParse(parts[4], radix: 36);
    if (seed == null || seed <= 0) return null;

    return PuzzleIdParams(
      gridSize:   size,
      difficulty: difficulty,
      gameMode:   gameMode,
      seed:       seed,
    );
  }
}
