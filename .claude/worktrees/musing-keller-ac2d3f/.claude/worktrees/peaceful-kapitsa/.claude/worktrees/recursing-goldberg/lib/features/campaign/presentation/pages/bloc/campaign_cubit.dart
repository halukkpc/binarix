import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/features/game/domain/usecases/get_level_progress.dart';
import 'package:binarix/features/campaign/presentation/pages/bloc/campaign_state.dart';

class CampaignCubit extends Cubit<CampaignState> {
  final GetLevelProgress _getLevelProgress;

  CampaignCubit({
    required GetLevelProgress getLevelProgress,
  })  : _getLevelProgress = getLevelProgress,
        super(const CampaignInitial());

  Future<void> loadProgress() async {
    emit(const CampaignLoading());
    try {
      final sizes = [4, 6, 8, 10, 12, 14];
      final Map<int, int> progress = {};
      int totalCompleted = 0;
      const int levelsPerSize = 125;
      const int totalPossible = levelsPerSize * 6;

      for (final size in sizes) {
        final current = await _getLevelProgress(size);
        progress[size] = current;
        totalCompleted += current.clamp(0, levelsPerSize);
      }

      final totalProgress = (totalCompleted / totalPossible) * 100;

      emit(CampaignLoaded(
        progress: progress,
        totalProgress: totalProgress,
      ));
    } catch (e) {
      emit(CampaignError('İlerleme yüklenemedi: $e'));
    }
  }
}
