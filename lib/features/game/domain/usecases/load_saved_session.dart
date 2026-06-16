import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/entities/session_slot.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';

class LoadSavedSession {
  final GameRepository _repository;
  const LoadSavedSession(this._repository);

  Future<GameSession?> call({SessionSlot? slot}) =>
      _repository.loadSavedSession(slot: slot);
}
