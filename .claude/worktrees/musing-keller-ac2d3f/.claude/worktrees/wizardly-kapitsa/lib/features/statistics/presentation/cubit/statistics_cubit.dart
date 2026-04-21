import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/features/statistics/domain/usecases/get_all_scores.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_state.dart';

class StatisticsCubit extends Cubit<StatisticsState> {
  final GetAllScores _getAllScores;

  StatisticsCubit(this._getAllScores) : super(StatisticsInitial());

  Future<void> loadScores() async {
    emit(StatisticsLoading());
    try {
      final scores = await _getAllScores();
      emit(StatisticsLoaded(scores));
    } catch (e) {
      emit(StatisticsError(e.toString()));
    }
  }
}
