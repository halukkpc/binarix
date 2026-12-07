import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/errors/binarix_exception.dart';
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/features/game/domain/entities/cell.dart';
import 'package:binarix/features/game/domain/services/board_violation_scanner.dart';
import 'package:binarix/features/game/domain/usecases/calculate_score.dart';
import 'package:binarix/features/game/domain/usecases/check_completion.dart';
import 'package:binarix/features/game/domain/usecases/generate_puzzle.dart';
import 'package:binarix/features/game/domain/usecases/get_hint.dart';
import 'package:binarix/features/game/domain/usecases/load_saved_session.dart';
import 'package:binarix/features/game/domain/usecases/validate_move.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/game/presentation/bloc/game_event.dart';
import 'package:binarix/features/game/presentation/bloc/game_state.dart';

/// Oyun BLoC — iş mantığı yok; yalnızca use case çağırır.
///
/// Her hücreye dokunulduğunda sıradaki değer döngüsü: boş → 0 → 1 → boş.
class GameBloc extends Bloc<GameEvent, GameState> {
  final GeneratePuzzle   _generatePuzzle;
  final ValidateMove     _validateMove;
  final CheckCompletion  _checkCompletion;
  final GetHint          _getHint;
  final CalculateScore   _calculateScore;
  final LoadSavedSession _loadSavedSession;
  final GameRepository   _repository;

  Timer? _timer;

  GameBloc({
    required GeneratePuzzle   generatePuzzle,
    required ValidateMove     validateMove,
    required CheckCompletion  checkCompletion,
    required GetHint          getHint,
    required CalculateScore   calculateScore,
    required LoadSavedSession loadSavedSession,
    required GameRepository   repository,
  })  : _generatePuzzle   = generatePuzzle,
        _validateMove     = validateMove,
        _checkCompletion  = checkCompletion,
        _getHint          = getHint,
        _calculateScore   = calculateScore,
        _loadSavedSession = loadSavedSession,
        _repository       = repository,
        super(const GameInitial()) {
    on<StartGame>(_onGameStarted);
    on<ResumeGame>(_onResumeGame);
    on<CellTapped>(_onCellTapped);
    on<TimerTicked>(_onTimerTicked);
    on<HintRequested>(_onHintRequested);
    on<UndoRequested>(_onUndoRequested);
    on<BoardReset>(_onBoardReset);
    on<ErrorsCheckRequested>(_onErrorsCheckRequested);
    on<GamePaused>(_onGamePaused);
    on<GameResumed>(_onGameResumed);
  }

  // ── Handlers ──────────────────────────────────────────

  Future<void> _onResumeGame(
    ResumeGame event,
    Emitter<GameState> emit,
  ) async {
    emit(const GameLoading());
    _cancelTimer();
    try {
      final session = await _loadSavedSession(slot: event.slot);
      if (session == null) {
        emit(const GameError('Kaydedilmiş oyun bulunamadı.'));
        return;
      }
      emit(GameInProgress(session: session));
      _startTimer();
    } catch (e) {
      emit(GameError('Oturum yüklenemedi: $e'));
    }
  }

  Future<void> _onGameStarted(
    StartGame event,
    Emitter<GameState> emit,
  ) async {
    emit(const GameLoading());
    _cancelTimer();
    try {
      final generated = await _generatePuzzle(
        gridSize:   event.gridSize,
        difficulty: event.difficulty,
        seed:       event.seed,
        gameMode:   event.gameMode,
      );
      final session = generated.copyWith(isDaily: event.isDaily, isFromId: event.isFromId);
      emit(GameInProgress(session: session));
      _startTimer();
    } on PuzzleGenerationException catch (e) {
      emit(GameError(e.message));
    } catch (e) {
      emit(GameError('Beklenmedik hata: $e'));
    }
  }

  Future<void> _onCellTapped(
    CellTapped event,
    Emitter<GameState> emit,
  ) async {
    final current = state;
    if (current is! GameInProgress) return;

    final session = current.session;
    final cell    = session.board.cellAt(event.row, event.col);
    if (cell.isGiven) return;

    // Döngü: boş → 0 → 1 → boş
    final int? nextValue = switch (cell.value) {
      null => 0,
      0    => 1,
      _    => null,
    };

    // §11: Hücre dokunuş sesi — her değişimde
    AudioService.instance.playCellTap();

    // Undo stack'e mevcut tahtayı kaydet — kapasite dolunca en ESKİ
    // kayıtlar atılır; aksi halde 30+ hamle sonrası undo eski tahtaya zıplar.
    final undoStack = [
      ...session.undoStack.length >= AppConstants.maxUndoSteps
          ? session.undoStack
              .sublist(session.undoStack.length - (AppConstants.maxUndoSteps - 1))
          : session.undoStack,
      session.board,
    ];

    final newCell = nextValue == null
        ? const Cell()
        : Cell(value: nextValue);

    var newBoard = session.board.setCell(event.row, event.col, newCell);

    // İhlal tespiti — sadece dolu hücreleri işaretle
    if (nextValue != null) {
      final isValid = await _validateMove(
        board: newBoard,
        row:   event.row,
        col:   event.col,
        value: nextValue,
      );
      if (!isValid) {
        // Amber işareti — kural ihlali
        newBoard = newBoard.setCell(
          event.row,
          event.col,
          Cell(value: nextValue, hasViolation: true),
        );
      }
    }

    final placedHasViolation = nextValue != null &&
        newBoard.cellAt(event.row, event.col).hasViolation;

    final newSession = session.copyWith(
      board:      newBoard,
      undoStack:  undoStack,
      moveCount:  session.moveCount + 1,
      errorCount: placedHasViolation
          ? session.errorCount + 1
          : session.errorCount,
      // Hamle sonrası önceki "Hataları Göster" taraması geçersiz kalır.
      violations: const [],
    );

    // Tamamlanma kontrolü
    final completed = await _checkCompletion(newBoard);
    if (completed) {
      _cancelTimer();
      // Önce son hamleyi yansıt: BoardWidget bu emit'te satır/sütun tamamlama
      // sesini + pop efektini çalar. Başarı sesiyle üst üste binmesin diye
      // başarım ekranı 1 sn sonra açılır; başarı sesi de o ekran belirince
      // (GameWinPage.initState) çalınır.
      emit(current.copyWith(session: newSession));
      await Future<void>.delayed(const Duration(seconds: 1));
      if (isClosed) return;

      final score = await _calculateScore(newSession.copyWith(isCompleted: true));
      emit(GameCompleted(session: newSession.copyWith(isCompleted: true), score: score));
      return;
    }

    // §11: Satır/sütun DOĞRU tamamlama sesi, görsel pop efektiyle birlikte
    // BoardWidget içinde (efektin tetiklendiği yerde) çalınır.

    emit(current.copyWith(session: newSession));
  }

  void _onTimerTicked(TimerTicked event, Emitter<GameState> emit) {
    final current = state;
    if (current is! GameInProgress) return;

    final newSession = current.session.copyWith(
      elapsed: current.session.elapsed + const Duration(seconds: 1),
    );
    emit(current.copyWith(session: newSession));
  }

  Future<void> _onHintRequested(
    HintRequested event,
    Emitter<GameState> emit,
  ) async {
    final current = state;
    if (current is! GameInProgress) return;

    final session = current.session;

    final hint = await _getHint(session);
    if (hint == null) return;

    final newBoard = session.board.setCell(
      hint.row,
      hint.col,
      Cell(value: hint.value, isGiven: true),
    );

    final newSession = session.copyWith(
      board:        newBoard,
      hintsUsed:    session.hintsUsed + 1,
      lastHintCell: hint.row * 100 + hint.col,
      hintNonce:    session.hintNonce + 1,
      violations:   const [],
    );

    final completed = await _checkCompletion(newBoard);
    if (completed) {
      _cancelTimer();
      final score = await _calculateScore(newSession.copyWith(isCompleted: true));
      emit(GameCompleted(session: newSession.copyWith(isCompleted: true), score: score));
      return;
    }

    emit(current.copyWith(session: newSession));
  }

  void _onUndoRequested(UndoRequested event, Emitter<GameState> emit) {
    final current = state;
    if (current is! GameInProgress) return;
    if (!current.session.canUndo) return;

    final undoStack = [...current.session.undoStack];
    final prevBoard = undoStack.removeLast();
    final newSession = current.session.copyWith(
      board:      prevBoard,
      undoStack:  undoStack,
      undoCount:  current.session.undoCount + 1,
      violations: const [],
    );
    emit(current.copyWith(session: newSession));
  }

  void _onBoardReset(BoardReset event, Emitter<GameState> emit) {
    final current = state;
    if (current is! GameInProgress) return;

    final session   = current.session;
    var   resetBoard = session.board;

    // Verilen hücreler dışındakileri temizle
    for (int r = 0; r < session.gridSize; r++) {
      for (int c = 0; c < session.gridSize; c++) {
        final cell = resetBoard.cellAt(r, c);
        if (!cell.isGiven) {
          resetBoard = resetBoard.setCell(r, c, const Cell());
        }
      }
    }

    emit(current.copyWith(
      session: session.copyWith(
        board:      resetBoard,
        undoStack:  const [],
        violations: const [],
      ),
    ));
  }

  /// "Hataları Göster" — tüm tahta taranır, ihlalli satır/sütunlar
  /// session.violations'a yazılır; görsel vurgu BoardWidget'ta tetiklenir.
  void _onErrorsCheckRequested(
    ErrorsCheckRequested event,
    Emitter<GameState> emit,
  ) {
    final current = state;
    if (current is! GameInProgress) return;

    final violations = scanBoardViolations(current.session.board);
    emit(current.copyWith(
      session: current.session.copyWith(violations: violations),
    ));
  }

  Future<void> _onGamePaused(GamePaused event, Emitter<GameState> emit) async {
    _cancelTimer();
    final current = state;
    if (current is GameInProgress) {
      await _repository.saveSession(current.session);
    }
  }

  void _onGameResumed(GameResumed event, Emitter<GameState> emit) {
    if (state is GameInProgress) _startTimer();
  }

  // ── Timer ──────────────────────────────────────────────

  void _startTimer() {
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      // close() öncesi kuyruğa giren bir event (örn. GameResumed) close()
      // SONRASINDA işlenip burada yeni bir Timer doğurabiliyor; bu durumda
      // close() çalıştığında bu timer henüz yok, asla cancel edilmiyor ve
      // 1 saniye sonra kapalı bloc'a add() çağırıp çöküyordu (Bad state:
      // Cannot add new events after calling close).
      (_) {
        if (!isClosed) add(const TimerTicked());
      },
    );
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _cancelTimer();
    return super.close();
  }
}
