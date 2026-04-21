import 'package:equatable/equatable.dart';

/// Skor kaydı değer nesnesi.
class ScoreRecord extends Equatable {
  final int      gridSize;
  final String   difficulty;
  final Duration duration;
  final int      score;
  final int      stars;
  final DateTime createdAt;

  const ScoreRecord({
    required this.gridSize,
    required this.difficulty,
    required this.duration,
    required this.score,
    required this.stars,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        gridSize,
        difficulty,
        duration,
        score,
        stars,
        createdAt,
      ];
}
