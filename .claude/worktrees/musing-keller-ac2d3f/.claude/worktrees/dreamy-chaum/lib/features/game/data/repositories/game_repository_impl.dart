import 'package:flutter/foundation.dart';

import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/services/puzzle_id_service.dart';
import 'package:binarix/core/errors/binarix_exception.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/hint_engine.dart';
import 'package:binarix/engine/plus_constraints.dart';
import 'package:binarix/engine/takuzu_board.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/engine/takuzu_generator.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/cell.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/entities/hint_data.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/game/data/datasources/game_local_data_source.dart';
import 'package:binarix/features/game/data/models/board_model.dart';

class GameRepositoryImpl implements GameRepository {
  final GameLocalDataSource _localDataSource;

  const GameRepositoryImpl({
    required GameLocalDataSource localDataSource,
  })  : _localDataSource = localDataSource;

  // ── Generate puzzle ────────────────────────────────────
  @override
  Future<GameSession> generatePuzzle({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
    int?                      seed,
    GameMode                  gameMode = GameMode.classic,
    bool                      isCampaign = false,
    int?                      campaignLevel,
  }) async {
    if (gameMode == GameMode.plus) {
      return _generatePlusSession(
        gridSize:   gridSize,
        difficulty: difficulty,
        seed:       seed,
        isCampaign: isCampaign,
        campaignLevel: campaignLevel,
      );
    }

    // Klasik mod — Engine Isolate'te çalışır.
    final effectiveSeed = seed ?? DateTime.now().millisecondsSinceEpoch;
    final result = await compute(
      _generateInIsolate,
      _GenerateParams(gridSize: gridSize, difficulty: difficulty, seed: effectiveSeed),
    );

    if (result == null) throw const PuzzleGenerationException();

    final puzzleId = PuzzleIdService().encode(
      gridSize:   gridSize,
      difficulty: difficulty,
      gameMode:   GameMode.classic,
      seed:       effectiveSeed,
    );

    return GameSession(
      board:      result.puzzle.toEntity(),
      solution:   result.solution.toEntity(),
      difficulty: difficulty,
      gridSize:   gridSize,
      isCampaign: isCampaign,
      campaignLevel: campaignLevel,
      puzzleId:   puzzleId,
    );
  }

  Future<GameSession> _generatePlusSession({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
    int?                      seed,
    bool                      isCampaign = false,
    int?                      campaignLevel,
  }) async {
    final effectiveSeed = seed ?? DateTime.now().millisecondsSinceEpoch;
    final result = await compute(
      _generatePlusInIsolate,
      _GenerateParams(gridSize: gridSize, difficulty: difficulty, seed: effectiveSeed),
    );

    if (result == null) throw const PuzzleGenerationException();

    final puzzleId = PuzzleIdService().encode(
      gridSize:   gridSize,
      difficulty: difficulty,
      gameMode:   GameMode.plus,
      seed:       effectiveSeed,
    );

    return GameSession(
      board:       result.puzzle.toEntity(),
      solution:    result.solution.toEntity(),
      difficulty:  difficulty,
      gridSize:    gridSize,
      gameMode:    GameMode.plus,
      constraints: result.constraints,
      isCampaign:  isCampaign,
      campaignLevel: campaignLevel,
      puzzleId:    puzzleId,
    );
  }

  // ── Validate move ──────────────────────────────────────
  @override
  Future<bool> isValidMove({
    required Board board,
    required int   row,
    required int   col,
    required int   value,
  }) async {
    final engine = _domainToEngine(board);
    engine.set(row, col, value);
    return engine.isValid();
  }

  // ── Check completion ───────────────────────────────────
  @override
  Future<bool> isCompleted(Board board) async {
    if (!board.isFull) return false;
    final engine = _domainToEngine(board);
    return engine.isSolved;
  }

  // ── Get hint ───────────────────────────────────────────
  @override
  Future<HintData?> getHint(GameSession session) async {
    final params = _HintParams(
      size:     session.gridSize,
      current:  _boardToFlat(session.board),
      solution: _boardToFlat(session.solution),
    );

    final result = await compute(_runHintEngineIsolate, params);
    if (result == null) return null;

    return HintData(
      row:            result.row,
      col:            result.col,
      value:          result.value,
      message:        result.message,
      level:          _mapHintLevel(result.level),
      highlightRows:  result.hlRows,
      highlightCols:  result.hlCols,
      highlightCells: result.hlCells,
    );
  }

  // ── Calculate & save score ─────────────────────────────
  @override
  Future<int> calculateAndSaveScore(GameSession session) async {
    final score = _scoreFormula(session);
    final stars = session.hintsUsed == 0 
        ? 3 
        : (session.hintsUsed == 1 ? 2 : 1);

    await _localDataSource.insertScore(
      ScoreRecord(
        gridSize:   session.gridSize,
        difficulty: session.difficulty.name,
        duration:   session.elapsed,
        score:      score,
        stars:      stars,
        createdAt:  DateTime.now(),
      ),
    );
    return score;
  }

  // ── Get scores ─────────────────────────────────────────
  @override
  Future<List<ScoreRecord>> getScores({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
  }) =>
      _localDataSource.queryScores(
        gridSize:   gridSize,
        difficulty: difficulty.name,
      );

  @override
  Future<List<ScoreRecord>> getAllScores() =>
      _localDataSource.queryAllScores();

  @override
  Future<int> getLevelProgress(int gridSize) =>
      _localDataSource.getLevelProgress(gridSize);

  @override
  Future<void> saveLevelProgress(int gridSize) =>
      _localDataSource.incrementLevelProgress(gridSize);

  // ── Helpers ────────────────────────────────────────────

  TakuzuBoard _domainToEngine(Board board) {
    final engine = TakuzuBoard(board.size);
    for (int r = 0; r < board.size; r++) {
      for (int c = 0; c < board.size; c++) {
        final v = board.cellAt(r, c).value;
        if (v != null) engine.set(r, c, v);
      }
    }
    return engine;
  }

  /// Board → düz int listesi (HintEngine için).
  List<int> _boardToFlat(Board board) {
    final n    = board.size;
    final flat = List<int>.filled(n * n, -1);
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        flat[r * n + c] = board.cellAt(r, c).value ?? -1;
      }
    }
    return flat;
  }

  /// HintEngineLevel → domain HintLevel dönüşümü.
  HintLevel _mapHintLevel(HintEngineLevel l) => switch (l) {
        HintEngineLevel.error       => HintLevel.error,
        HintEngineLevel.consecutive => HintLevel.consecutive,
        HintEngineLevel.gap         => HintLevel.gap,
        HintEngineLevel.quota       => HintLevel.quota,
        HintEngineLevel.uniqueness  => HintLevel.uniqueness,
        HintEngineLevel.constant      => HintLevel.constant,
        HintEngineLevel.chainReaction => HintLevel.chainReaction,
        HintEngineLevel.fallback      => HintLevel.fallback,
      };

  int _scoreFormula(GameSession session) {
    final base         = session.gridSize * session.gridSize * 10;
    final diffMult     = _difficultyMultiplier(session.difficulty);
    final timePenalty  = (session.elapsed.inSeconds / 10).floor();
    final hintPenalty  = session.hintsUsed * AppConstants.hintPenaltySeconds;
    final perfectBonus = (session.hintsUsed == 0 && session.moveCount <= session.gridSize * session.gridSize)
        ? AppConstants.scorePerfectBonus
        : 0;

    return ((base * diffMult) - timePenalty - hintPenalty + perfectBonus)
        .clamp(0, 999999)
        .toInt();
  }

  double _difficultyMultiplier(TakuzuDifficulty d) => switch (d) {
        TakuzuDifficulty.easy   => 1.0,
        TakuzuDifficulty.medium => 1.5,
        TakuzuDifficulty.hard   => 2.5,
        TakuzuDifficulty.expert => 4.0,
      };
}

// ── Isolate helpers ────────────────────────────────────────

class _GenerateParams {
  final int              gridSize;
  final TakuzuDifficulty difficulty;
  final int              seed;
  const _GenerateParams({
    required this.gridSize,
    required this.difficulty,
    required this.seed,
  });
}

class _GenerateResult {
  final BoardModel puzzle;
  final BoardModel solution;
  const _GenerateResult({required this.puzzle, required this.solution});
}

class _GeneratePlusResult {
  final BoardModel    puzzle;
  final BoardModel    solution;
  final PlusConstraints constraints;
  const _GeneratePlusResult({
    required this.puzzle,
    required this.solution,
    required this.constraints,
  });
}

_GenerateResult? _generateInIsolate(_GenerateParams params) {
  final generator = TakuzuGenerator(seed: params.seed); // seed artık her zaman dolu
  final result    = generator.generate(
    size:       params.gridSize,
    difficulty: params.difficulty,
  );
  if (result == null) return null;

  final puzzleBoard   = Board(
    size:  params.gridSize,
    cells: _engineToBoard(result.puzzle, params.gridSize),
  );
  final solutionBoard = Board(
    size:  params.gridSize,
    cells: _engineToBoard(result.solution, params.gridSize),
  );

  return _GenerateResult(
    puzzle:   BoardModel.fromEntity(puzzleBoard),
    solution: BoardModel.fromEntity(solutionBoard),
  );
}

_GeneratePlusResult? _generatePlusInIsolate(_GenerateParams params) {
  final generator = TakuzuGenerator(seed: params.seed);
  final result    = generator.generatePlus(
    size:       params.gridSize,
    difficulty: params.difficulty,
  );
  if (result == null) return null;

  final puzzleBoard   = Board(
    size:  params.gridSize,
    cells: _engineToBoard(result.puzzle, params.gridSize),
  );
  final solutionBoard = Board(
    size:  params.gridSize,
    cells: _engineToBoard(result.solution, params.gridSize),
  );

  return _GeneratePlusResult(
    puzzle:      BoardModel.fromEntity(puzzleBoard),
    solution:    BoardModel.fromEntity(solutionBoard),
    constraints: result.constraints,
  );
}

List<List<Cell>> _engineToBoard(TakuzuBoard engine, int size) =>
    List.generate(
      size,
      (r) => List.generate(
        size,
        (c) {
          final v = engine.get(r, c);
          return Cell(
            value:   v == -1 ? null : v,
            isGiven: v != -1,
          );
        },
        growable: false,
      ),
      growable: false,
    );

// ── Hint Engine isolate yardımcıları ──────────────────────────────────────────

class _HintParams {
  final int       size;
  final List<int> current;
  final List<int> solution;
  const _HintParams({
    required this.size,
    required this.current,
    required this.solution,
  });
}

HintEngineResult? _runHintEngineIsolate(_HintParams p) =>
    runHintEngine(HintEngineParams(
      size:     p.size,
      current:  p.current,
      solution: p.solution,
    ));
