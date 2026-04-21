import 'package:binarix/features/game/domain/repositories/game_repository.dart';

class GetLevelProgress {
  final GameRepository _repository;
  const GetLevelProgress(this._repository);

  Future<int> call(int gridSize) => _repository.getLevelProgress(gridSize);
}
