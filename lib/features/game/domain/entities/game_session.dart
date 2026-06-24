import 'package:equatable/equatable.dart';

import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/plus_constraints.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/line_violation.dart';
import 'package:binarix/features/game/domain/entities/session_slot.dart';

/// Tek bir oyun oturumunun tüm durumunu tutar.
class GameSession extends Equatable {
  final Board            board;
  final Board            solution;
  final TakuzuDifficulty difficulty;
  final int              gridSize;
  final Duration         elapsed;
  final int              hintsUsed;
  final int              errorCount;
  final int              undoCount;
  final int              moveCount;
  final bool             isCompleted;
  final String?          lastHintMessage;
  final List<LineViolation> violations;
  final List<Board>      undoStack;
  final GameMode         gameMode;
  final PlusConstraints  constraints;
  final String?          puzzleId;
  final bool             isDaily;
  final bool             isFromId;

  const GameSession({
    required this.board,
    required this.solution,
    required this.difficulty,
    required this.gridSize,
    this.elapsed     = Duration.zero,
    this.hintsUsed   = 0,
    this.errorCount  = 0,
    this.undoCount   = 0,
    this.moveCount   = 0,
    this.isCompleted = false,
    this.lastHintMessage,
    this.violations  = const [],
    this.undoStack          = const [],
    this.gameMode           = GameMode.classic,
    this.constraints        = PlusConstraints.empty,
    this.puzzleId,
    this.isDaily   = false,
    this.isFromId  = false,
  });

  GameSession copyWith({
    Board?            board,
    Board?            solution,
    TakuzuDifficulty? difficulty,
    int?              gridSize,
    Duration?         elapsed,
    int?              hintsUsed,
    int?              errorCount,
    int?              undoCount,
    int?              moveCount,
    bool?             isCompleted,
    String?           lastHintMessage,
    bool              clearHintMessage = false,
    List<LineViolation>? violations,
    List<Board>?      undoStack,
    GameMode?         gameMode,
    PlusConstraints?  constraints,
    String?           puzzleId,
    bool?             isDaily,
    bool?             isFromId,
  }) =>
      GameSession(
        board:       board       ?? this.board,
        solution:    solution    ?? this.solution,
        difficulty:  difficulty  ?? this.difficulty,
        gridSize:    gridSize    ?? this.gridSize,
        elapsed:     elapsed     ?? this.elapsed,
        hintsUsed:   hintsUsed   ?? this.hintsUsed,
        errorCount:  errorCount  ?? this.errorCount,
        undoCount:   undoCount   ?? this.undoCount,
        moveCount:   moveCount   ?? this.moveCount,
        isCompleted:     isCompleted     ?? this.isCompleted,
        lastHintMessage: clearHintMessage ? null : (lastHintMessage ?? this.lastHintMessage),
        violations:      violations      ?? this.violations,
        undoStack:       undoStack       ?? this.undoStack,
        gameMode:    gameMode    ?? this.gameMode,
        constraints: constraints ?? this.constraints,
        puzzleId:    puzzleId    ?? this.puzzleId,
        isDaily:     isDaily     ?? this.isDaily,
        isFromId:    isFromId    ?? this.isFromId,
      );

  bool get canUndo => undoStack.isNotEmpty;

  Set<int> get violatingRows =>
      {for (final v in violations) if (v.isRow) v.index};

  Set<int> get violatingCols =>
      {for (final v in violations) if (!v.isRow) v.index};

  SessionSlot get slot {
    if (isDaily)  return SessionSlot.daily;
    if (isFromId) return SessionSlot.id;
    return SessionSlot.difficulty;
  }

  @override
  List<Object?> get props => [
        board, solution, difficulty, gridSize,
        elapsed, hintsUsed, errorCount, undoCount, moveCount, isCompleted,
        lastHintMessage, violations, undoStack,
        gameMode, constraints, puzzleId, isDaily, isFromId,
      ];
}
