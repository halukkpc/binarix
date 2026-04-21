import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';

class CalculateScore {
  final GameRepository _repository;
  const CalculateScore(this._repository);

  Future<int> call(GameSession session) =>
      _repository.calculateAndSaveScore(session);
}
