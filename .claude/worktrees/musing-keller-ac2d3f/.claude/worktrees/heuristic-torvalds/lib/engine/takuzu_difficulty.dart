/// Difficulty levels for Takuzu puzzles.
/// Each level defines its own fill ratio (visible cells) and the
/// required logical reasoning depth.
enum TakuzuDifficulty {
  easy(
    label: 'Başlangıç\nKolay',
    fillRatio: 0.65,
    maxLookAhead: 0,
    requiresUniqueness: false,
    requiresHypothesis: false,
  ),
  medium(
    label: 'Orta\nSeviye',
    fillRatio: 0.50,
    maxLookAhead: 2,
    requiresUniqueness: false,
    requiresHypothesis: false,
  ),
  hard(
    label: 'Zor\nSeviye',
    fillRatio: 0.35,
    maxLookAhead: 4,
    requiresUniqueness: true,
    requiresHypothesis: true,
  ),
  expert(
    label: 'Uzman\nZorlu',
    fillRatio: 0.235,
    maxLookAhead: 8,
    requiresUniqueness: true,
    requiresHypothesis: true,
  );

  final String label;
  final double fillRatio;
  final int maxLookAhead;
  final bool requiresUniqueness;
  final bool requiresHypothesis;

  const TakuzuDifficulty({
    required this.label,
    required this.fillRatio,
    required this.maxLookAhead,
    required this.requiresUniqueness,
    required this.requiresHypothesis,
  });

  /// Returns the actual fill ratio to use for the given [size].
  /// Smaller grids (≤6) use slightly higher ratios to keep them solvable.
  double getFillRatio(int size) {
    if (size <= 6) {
      return switch (this) {
        TakuzuDifficulty.easy   => 0.75,
        TakuzuDifficulty.medium => 0.60,
        TakuzuDifficulty.hard   => 0.45,
        TakuzuDifficulty.expert => 0.30,
      };
    }
    return fillRatio;
  }

  /// Number of cells that should be initially visible.
  int visibleCount(int size) =>
      (size * size * getFillRatio(size)).round().clamp(4, size * size - 1);

  /// Colour code for UI (Flutter int).
  int get colorValue => switch (this) {
        easy   => 0xFF4CAF50,
        medium => 0xFF5F91B8,
        hard   => 0xFFF44336,
        expert => 0xFF9C27B0,
      };

  /// Matches a logical score (sum of rule weights) against this difficulty.
  bool matchesScore(int logicScore) => switch (this) {
    easy   => logicScore <= 300,
    medium => logicScore <= 1500,
    hard   => logicScore <= 8000,
    expert => true,
  };

  /// Backward‑compatible bridge that converts iteration count to logic score.
  bool matchesIterations(int iterations, int size) {
    final scale = (size * size) ~/ 16;
    final logicScore = scale > 0 ? (iterations * 12) ~/ scale : iterations * 12;
    return matchesScore(logicScore);
  }
}