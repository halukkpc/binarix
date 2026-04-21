import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';

/// Belirli bir boyut ve zorluk için skorları getiren use case.
class GetScores {
  final GameRepository _repository;

  const GetScores(this._repository);

  Future<List<ScoreRecord>> call({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
  }) =>
      _repository.getScores(
        gridSize:   gridSize,
        difficulty: difficulty,
      );
}
