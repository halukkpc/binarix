import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';

class GeneratePuzzle {
  final GameRepository _repository;
  const GeneratePuzzle(this._repository);

  Future<GameSession> call({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
    int?                      seed,
    GameMode                  gameMode = GameMode.classic,
  }) =>
      _repository.generatePuzzle(
        gridSize:   gridSize,
        difficulty: difficulty,
        seed:       seed,
        gameMode:   gameMode,
      );
}
