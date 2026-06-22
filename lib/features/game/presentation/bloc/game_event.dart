import 'package:equatable/equatable.dart';

import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/entities/session_slot.dart';

/// Oyun BLoC olayları — sealed class ile exhaustive switch garantisi.
sealed class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

/// Yeni bulmaca oluşturma isteği.
final class StartGame extends GameEvent {
  final int              gridSize;
  final TakuzuDifficulty difficulty;
  final int?             seed;
  final GameMode         gameMode;
  final bool             isDaily;
  final bool             isFromId;

  const StartGame({
    required this.gridSize,
    required this.difficulty,
    this.seed,
    this.gameMode  = GameMode.classic,
    this.isDaily   = false,
    this.isFromId  = false,
  });

  @override
  List<Object?> get props => [gridSize, difficulty, seed, gameMode, isDaily, isFromId];
}

/// Kullanıcı bir hücreye dokundu.
final class CellTapped extends GameEvent {
  final int row;
  final int col;

  const CellTapped({required this.row, required this.col});

  @override
  List<Object?> get props => [row, col];
}

/// Zamanlayıcı tik attı (her saniye).
final class TimerTicked extends GameEvent {
  const TimerTicked();
}

/// Kullanıcı ipucu istedi.
final class HintRequested extends GameEvent {
  const HintRequested();
}

/// Kullanıcı geri al tuşuna bastı.
final class UndoRequested extends GameEvent {
  const UndoRequested();
}

/// Kullanıcı tahtayı sıfırladı.
final class BoardReset extends GameEvent {
  const BoardReset();
}

/// Kullanıcı "Hataları Göster" butonuna bastı — tahta taranır, ihlalli
/// satır/sütunlar bulunur ve görsel olarak işaretlenir.
final class ErrorsCheckRequested extends GameEvent {
  const ErrorsCheckRequested();
}

/// Oyun duraklatıldı (bilgi paneli açıldı vb.) — timer durur.
final class GamePaused extends GameEvent {
  const GamePaused();
}

/// Oyun devam ettirildi — timer yeniden başlar.
final class GameResumed extends GameEvent {
  const GameResumed();
}

/// Kaydedilmiş oturumu yükle ve devam et.
final class ResumeGame extends GameEvent {
  final SessionSlot slot;
  const ResumeGame({required this.slot});

  @override
  List<Object?> get props => [slot];
}

