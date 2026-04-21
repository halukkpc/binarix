import 'package:equatable/equatable.dart';

import 'package:binarix/features/game/domain/entities/game_session.dart';

/// Oyun BLoC durumları — sealed class.
sealed class GameState extends Equatable {
  const GameState();

  @override
  List<Object?> get props => [];
}

/// Bulmaca henüz yüklenmedi / başlangıç durumu.
final class GameInitial extends GameState {
  const GameInitial();
}

/// Bulmaca üretiliyor (Isolate çalışıyor).
final class GameLoading extends GameState {
  const GameLoading();
}

/// Oyun aktif; tahta oynanabilir durumda.
final class GameInProgress extends GameState {
  final GameSession session;
  final bool        isTimerRunning;

  const GameInProgress({
    required this.session,
    this.isTimerRunning = true,
  });

  GameInProgress copyWith({
    GameSession? session,
    bool?        isTimerRunning,
  }) =>
      GameInProgress(
        session:        session        ?? this.session,
        isTimerRunning: isTimerRunning ?? this.isTimerRunning,
      );

  @override
  List<Object?> get props => [session, isTimerRunning];
}

/// Oyun tamamlandı.
final class GameCompleted extends GameState {
  final GameSession session;
  final int         score;

  const GameCompleted({
    required this.session,
    required this.score,
  });

  @override
  List<Object?> get props => [session, score];
}

/// Hata oluştu.
final class GameError extends GameState {
  final String message;

  const GameError(this.message);

  @override
  List<Object?> get props => [message];
}
