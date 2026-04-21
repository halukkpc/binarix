import 'package:equatable/equatable.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';

sealed class StatisticsState extends Equatable {
  const StatisticsState();

  @override
  List<Object?> get props => [];
}

final class StatisticsInitial extends StatisticsState {}

final class StatisticsLoading extends StatisticsState {}

final class StatisticsLoaded extends StatisticsState {
  final List<ScoreRecord> scores;
  const StatisticsLoaded(this.scores);

  @override
  List<Object?> get props => [scores];
}

final class StatisticsError extends StatisticsState {
  final String message;
  const StatisticsError(this.message);

  @override
  List<Object?> get props => [message];
}
