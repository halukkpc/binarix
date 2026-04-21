import 'package:equatable/equatable.dart';

import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/plus_constraints.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/hint_data.dart';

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
  final HintData?        activeHint;
  final int              hintStage;
  final List<Board>      undoStack;
  final GameMode         gameMode;
  final PlusConstraints  constraints;
  final bool             isCampaign;
  final int?             campaignLevel;
  final String?          puzzleId;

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
    this.activeHint,
    this.hintStage          = 0,
    this.undoStack          = const [],
    this.gameMode           = GameMode.classic,
    this.constraints        = PlusConstraints.empty,
    this.isCampaign         = false,
    this.campaignLevel,
    this.puzzleId,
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
    HintData?         activeHint,
    int?              hintStage,
    bool              clearHint = false,
    List<Board>?      undoStack,
    GameMode?         gameMode,
    PlusConstraints?  constraints,
    bool?             isCampaign,
    int?              campaignLevel,
    String?           puzzleId,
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
        isCompleted: isCompleted ?? this.isCompleted,
        activeHint:  clearHint ? null : (activeHint ?? this.activeHint),
        hintStage:   hintStage   ?? this.hintStage,
        undoStack:   undoStack   ?? this.undoStack,
        gameMode:    gameMode    ?? this.gameMode,
        constraints: constraints ?? this.constraints,
        isCampaign:  isCampaign  ?? this.isCampaign,
        campaignLevel: campaignLevel ?? this.campaignLevel,
        puzzleId:    puzzleId    ?? this.puzzleId,
      );

  bool get canUndo => undoStack.isNotEmpty;

  @override
  List<Object?> get props => [
        board, solution, difficulty, gridSize,
        elapsed, hintsUsed, moveCount, isCompleted,
        activeHint, hintStage, isCampaign, campaignLevel, puzzleId,
      ];
}
