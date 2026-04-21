import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/statistics/domain/usecases/get_scores.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_state.dart';

class StatisticsCubit extends Cubit<StatisticsState> {
  final GetScores _getScores;

  StatisticsCubit(this._getScores) : super(StatisticsInitial());

  Future<void> loadScores({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
  }) async {
    emit(StatisticsLoading());
    try {
      final scores = await _getScores(
        gridSize:   gridSize,
        difficulty: difficulty,
      );
      emit(StatisticsLoaded(scores));
    } catch (e) {
      emit(StatisticsError(e.toString()));
    }
  }
}
