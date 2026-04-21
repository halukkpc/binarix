import 'package:equatable/equatable.dart';

sealed class CampaignState extends Equatable {
  const CampaignState();

  @override
  List<Object?> get props => [];
}

final class CampaignInitial extends CampaignState {
  const CampaignInitial();
}

final class CampaignLoading extends CampaignState {
  const CampaignLoading();
}

final class CampaignLoaded extends CampaignState {
  final Map<int, int> progress; // gridSize -> completedLevels
  final double        totalProgress;

  const CampaignLoaded({
    required this.progress,
    required this.totalProgress,
  });

  @override
  List<Object?> get props => [progress, totalProgress];
}

final class CampaignError extends CampaignState {
  final String message;
  const CampaignError(this.message);

  @override
  List<Object?> get props => [message];
}
