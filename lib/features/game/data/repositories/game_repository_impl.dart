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
import 'package:binarix/features/game/domain/entities/session_slot.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/game/data/datasources/game_local_data_source.dart';
import 'package:binarix/features/game/data/models/board_model.dart';

class GameRepositoryImpl implements GameRepository {
  final GameLocalDataSource _localDataSource;

  GameRepositoryImpl({
    required GameLocalDataSource localDataSource,
  })  : _localDataSource = localDataSource;

  // Önbellek: hazır bulmacalar ve üretim-devam eden slotlar.
  final Map<String, GameSession> _ready = {};
  final Set<String> _warming = {};

  String _cacheKey(int gridSize, TakuzuDifficulty difficulty, GameMode gameMode) =>
      '${gridSize}_${difficulty.name}_${gameMode.name}';

  // ── Generate puzzle ────────────────────────────────────
  @override
  Future<GameSession> generatePuzzle({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
    int?                      seed,
    GameMode                  gameMode = GameMode.classic,
  }) async {
    // Deterministik isteklerde (seed verilmişse) önbellek atlanır.
    if (seed == null) {
      final key = _cacheKey(gridSize, difficulty, gameMode);
      if (_ready.containsKey(key)) {
        final cached = _ready.remove(key)!;
        _triggerWarmUp(gridSize, difficulty, gameMode);
        return cached;
      }
    }

    final session = await _generate(
      gridSize:   gridSize,
      difficulty: difficulty,
      seed:       seed ?? DateTime.now().millisecondsSinceEpoch,
      gameMode:   gameMode,
    );

    // Üretim tamamlanınca bir sonraki bulmacayı arka planda hazırla.
    if (seed == null) _triggerWarmUp(gridSize, difficulty, gameMode);
    return session;
  }

  /// Saf üretim — önbellek mantığı içermez; hem public hem warmup tarafından kullanılır.
  Future<GameSession> _generate({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
    required int              seed,
    GameMode                  gameMode = GameMode.classic,
  }) async {
    if (gameMode == GameMode.plus) {
      final result = await compute(
        _generatePlusInIsolate,
        _GenerateParams(gridSize: gridSize, difficulty: difficulty, seed: seed),
      );
      if (result == null) throw const PuzzleGenerationException();
      final puzzleId = PuzzleIdService().encode(
        gridSize: gridSize, difficulty: difficulty,
        gameMode: GameMode.plus, seed: seed,
      );
      return GameSession(
        board:       result.puzzle.toEntity(),
        solution:    result.solution.toEntity(),
        difficulty:  difficulty,
        gridSize:    gridSize,
        gameMode:    GameMode.plus,
        constraints: result.constraints,
        puzzleId:    puzzleId,
      );
    }

    final result = await compute(
      _generateInIsolate,
      _GenerateParams(gridSize: gridSize, difficulty: difficulty, seed: seed),
    );
    if (result == null) throw const PuzzleGenerationException();
    final puzzleId = PuzzleIdService().encode(
      gridSize: gridSize, difficulty: difficulty,
      gameMode: GameMode.classic, seed: seed,
    );
    return GameSession(
      board:      result.puzzle.toEntity(),
      solution:   result.solution.toEntity(),
      difficulty: difficulty,
      gridSize:   gridSize,
      puzzleId:   puzzleId,
    );
  }

  @override
  void warmUp({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
    GameMode                  gameMode = GameMode.classic,
  }) => _triggerWarmUp(gridSize, difficulty, gameMode);

  /// Arka planda bir sonraki bulmacayı üretip önbelleğe alır.
  void _triggerWarmUp(int gridSize, TakuzuDifficulty difficulty, GameMode gameMode) {
    final key = _cacheKey(gridSize, difficulty, gameMode);
    if (_warming.contains(key) || _ready.containsKey(key)) return;
    _warming.add(key);
    _generate(
      gridSize:   gridSize,
      difficulty: difficulty,
      seed:       DateTime.now().millisecondsSinceEpoch,
      gameMode:   gameMode,
    ).then((session) {
      _ready[key] = session;
      _warming.remove(key);
    // ignore: avoid_catches_without_on_clauses
    }).catchError((_) { _warming.remove(key); });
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

  // ── Session persistence ────────────────────────────────
  @override
  Future<void> saveSession(GameSession session) async {
    await _localDataSource.saveSession(
      board:          BoardModel.fromEntity(session.board),
      solution:       BoardModel.fromEntity(session.solution),
      difficulty:     session.difficulty.name,
      gridSize:       session.gridSize,
      elapsedSeconds: session.elapsed.inSeconds,
      hintsUsed:      session.hintsUsed,
      moveCount:      session.moveCount,
      gameMode:       session.gameMode.name,
      slot:           session.slot,
      puzzleId:       session.puzzleId,
      isDaily:        session.isDaily,
      isFromId:       session.isFromId,
    );
  }

  @override
  Future<GameSession?> loadSavedSession({SessionSlot? slot}) async {
    if (slot != null) {
      return _loadFromSlot(slot);
    }
    // Slot belirtilmemişse ilk bulunan session'ı döndür (ResumeGame için)
    for (final s in SessionSlot.values) {
      final session = await _loadFromSlot(s);
      if (session != null) return session;
    }
    return null;
  }

  Future<GameSession?> _loadFromSlot(SessionSlot slot) async {
    final data = await _localDataSource.loadSession(slot);
    if (data == null) return null;
    try {
      final board    = BoardModel.fromJson(data['board'] as Map<String, dynamic>).toEntity();
      final solution = BoardModel.fromJson(data['solution'] as Map<String, dynamic>).toEntity();
      final diff     = TakuzuDifficulty.values.byName(data['difficulty'] as String);
      final mode     = GameMode.values.byName((data['gameMode'] as String?) ?? 'classic');
      return GameSession(
        board:      board,
        solution:   solution,
        difficulty: diff,
        gridSize:   data['gridSize']       as int,
        elapsed:    Duration(seconds: data['elapsedSeconds'] as int),
        hintsUsed:  data['hintsUsed']      as int,
        moveCount:  data['moveCount']      as int,
        gameMode:   mode,
        puzzleId:   data['puzzleId'] as String?,
        isDaily:    (data['isDaily']  as bool?) ?? false,
        isFromId:   (data['isFromId'] as bool?) ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearSavedSession({SessionSlot? slot}) async {
    if (slot != null) {
      await _localDataSource.clearSession(slot);
    } else {
      for (final s in SessionSlot.values) {
        await _localDataSource.clearSession(s);
      }
    }
  }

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
