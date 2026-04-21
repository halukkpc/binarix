import 'package:binarix/features/game/domain/repositories/game_repository.dart';

class SaveLevelProgress {
  final GameRepository _repository;
  const SaveLevelProgress(this._repository);

  Future<void> call(int gridSize) => _repository.saveLevelProgress(gridSize);
}
