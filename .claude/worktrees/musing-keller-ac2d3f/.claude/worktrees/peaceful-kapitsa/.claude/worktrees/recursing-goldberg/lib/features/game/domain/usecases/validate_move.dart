import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';

class ValidateMove {
  final GameRepository _repository;
  const ValidateMove(this._repository);

  Future<bool> call({
    required Board board,
    required int   row,
    required int   col,
    required int   value,
  }) =>
      _repository.isValidMove(
        board: board,
        row:   row,
        col:   col,
        value: value,
      );
}
