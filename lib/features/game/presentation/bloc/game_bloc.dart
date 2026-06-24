import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/errors/binarix_exception.dart';
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/cell.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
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
/// Her hücreye dokunulduğunda sıradaki değer döngüsü: boş → 1 → 0 → boş.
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

    // Döngü: boş → 1 → 0 → boş
    final nextValue = switch (cell.value) {
      null => 1,
      1    => 0,
      _    => null,
    };

    // §11: Hücre dokunuş sesi — her değişimde
    AudioService.instance.playCellTap();

    // Undo stack'e mevcut tahtayı kaydet
    final undoStack = [
      ...session.undoStack.take(AppConstants.maxUndoSteps - 1),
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
      // §11: Bulmaca tamamlama sesi
      AudioService.instance.playPuzzleComplete();
      
      final score = await _calculateScore(newSession.copyWith(isCompleted: true));
      emit(GameCompleted(session: newSession.copyWith(isCompleted: true), score: score));
      return;
    }

    // §11: İhlalsiz hamle sonrası satır/sütun kontrolü — tamamlananlar varsa ses çal
    if (nextValue != null && !newBoard.cellAt(event.row, event.col).hasViolation) {
      _checkAndPlayRowComplete(newBoard, event.row, event.col, session);
    }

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

    // Hata ipucu: değer yerleştirme, sadece mesaj göster
    if (hint.isError || hint.value == null) {
      emit(current.copyWith(
        session: session.copyWith(lastHintMessage: hint.message),
      ));
      return;
    }

    // Normal ipucu: değeri hemen yerleştir, mesajı kaydet
    final newBoard = session.board.setCell(
      hint.row,
      hint.col,
      Cell(value: hint.value, isGiven: true),
    );

    final newSession = session.copyWith(
      board:           newBoard,
      hintsUsed:       session.hintsUsed + 1,
      lastHintMessage: hint.message,
      violations:      const [],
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

  // ── Ses yardımcısı ─────────────────────────────────────

  /// §11.1: Hamle sonrasında etkilenen satır/sütun yeni tamamlandıysa ses çalar.
  ///
  /// 'Yeni tamamlandı' = önceki tahtada o satır/sütun eksikti, yeni tahtada doldu.
  void _checkAndPlayRowComplete(
    Board newBoard,
    int   row,
    int   col,
    GameSession prevSession,
  ) {
    final prevBoard = prevSession.board;
    final rowNowFull = newBoard.cells[row].every((c) => !c.isEmpty);
    final rowWasFull = prevBoard.cells[row].every((c) => !c.isEmpty);

    // Sütun kontrolü
    final colNowFull = List.generate(
      newBoard.size,
      (r) => newBoard.cellAt(r, col),
    ).every((c) => !c.isEmpty);
    final colWasFull = List.generate(
      prevBoard.size,
      (r) => prevBoard.cellAt(r, col),
    ).every((c) => !c.isEmpty);

    if ((rowNowFull && !rowWasFull) || (colNowFull && !colWasFull)) {
      AudioService.instance.playRowComplete();
    }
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
