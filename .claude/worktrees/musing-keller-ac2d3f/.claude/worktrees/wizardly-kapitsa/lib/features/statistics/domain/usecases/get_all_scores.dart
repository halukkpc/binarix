import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';

/// Tüm skorları filtre olmadan getiren use case.
class GetAllScores {
  final GameRepository _repository;

  const GetAllScores(this._repository);

  Future<List<ScoreRecord>> call() => _repository.getAllScores();
}
