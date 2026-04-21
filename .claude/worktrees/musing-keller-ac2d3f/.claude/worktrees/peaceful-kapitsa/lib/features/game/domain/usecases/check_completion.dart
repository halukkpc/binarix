import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';

class CheckCompletion {
  final GameRepository _repository;
  const CheckCompletion(this._repository);

  Future<bool> call(Board board) => _repository.isCompleted(board);
}
