import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/entities/hint_data.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';

class GetHint {
  final GameRepository _repository;
  const GetHint(this._repository);

  Future<HintData?> call(GameSession session) =>
      _repository.getHint(session);
}
