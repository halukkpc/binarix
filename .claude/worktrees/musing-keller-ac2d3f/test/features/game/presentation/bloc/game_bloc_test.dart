/// GameBloc birim testleri.
///
/// Tüm use case bağımlılıkları mocktail ile sahte uygulamalarla değiştirilmiştir.
/// AudioService singleton'ı CellTapped testlerini engeller; o handler
/// ayrı entegrasyon testlerine bırakılmıştır.
///
/// Koşturma: `flutter test test/features/game/presentation/bloc/game_bloc_test.dart`
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';

import 'package:binarix/core/errors/binarix_exception.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/cell.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/entities/hint_data.dart';
import 'package:binarix/features/game/domain/usecases/calculate_score.dart';
import 'package:binarix/features/game/domain/usecases/check_completion.dart';
import 'package:binarix/features/game/domain/usecases/generate_puzzle.dart';
import 'package:binarix/features/game/domain/usecases/get_hint.dart';
import 'package:binarix/features/game/domain/usecases/validate_move.dart';
import 'package:binarix/features/game/presentation/bloc/game_bloc.dart';
import 'package:binarix/features/game/presentation/bloc/game_event.dart';
import 'package:binarix/features/game/presentation/bloc/game_state.dart';

class MockGeneratePuzzle  extends Mock implements GeneratePuzzle  {}
class MockValidateMove    extends Mock implements ValidateMove    {}
class MockCheckCompletion extends Mock implements CheckCompletion {}
class MockGetHint         extends Mock implements GetHint         {}
class MockCalculateScore  extends Mock implements CalculateScore  {}
class FakeBoard           extends Fake implements Board           {}
class FakeGameSession     extends Fake implements GameSession     {}

void main() {
  late MockGeneratePuzzle  mockGeneratePuzzle;
  late MockValidateMove    mockValidateMove;
  late MockCheckCompletion mockCheckCompletion;
  late MockGetHint         mockGetHint;
  late MockCalculateScore  mockCalculateScore;

  setUpAll(() {
    registerFallbackValue(FakeBoard());
    registerFallbackValue(FakeGameSession());
    registerFallbackValue(TakuzuDifficulty.easy);
    registerFallbackValue(GameMode.classic);
  });

  setUp(() {
    mockGeneratePuzzle  = MockGeneratePuzzle();
    mockValidateMove    = MockValidateMove();
    mockCheckCompletion = MockCheckCompletion();
    mockGetHint         = MockGetHint();
    mockCalculateScore  = MockCalculateScore();
  });

  GameBloc buildBloc() => GameBloc(
        generatePuzzle:  mockGeneratePuzzle,
        validateMove:    mockValidateMove,
        checkCompletion: mockCheckCompletion,
        getHint:         mockGetHint,
        calculateScore:  mockCalculateScore,
      );

  // Temel oturum — tüm testler için paylaşılan başlangıç GameSession.
  final baseSession = GameSession(
    board:      Board.empty(4),
    solution:   Board.empty(4),
    difficulty: TakuzuDifficulty.easy,
    gridSize:   4,
  );

  // ── StartGame ──────────────────────────────────────────────────────────

  group('StartGame', () {
    blocTest<GameBloc, GameState>(
      'başarılı bulmaca üretimi: GameLoading → GameInProgress yaymalı',
      build: () {
        when(() => mockGeneratePuzzle(
              gridSize:   any(named: 'gridSize'),
              difficulty: any(named: 'difficulty'),
              seed:       any(named: 'seed'),
              gameMode:   any(named: 'gameMode'),
            )).thenAnswer((_) async => baseSession);
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const StartGame(gridSize: 4, difficulty: TakuzuDifficulty.easy)),
      expect: () => [
        isA<GameLoading>(),
        isA<GameInProgress>().having((s) => s.session, 'session', baseSession),
      ],
      verify: (_) {
        verify(() => mockGeneratePuzzle(
              gridSize:   4,
              difficulty: TakuzuDifficulty.easy,
              seed:       any(named: 'seed'),
              gameMode:   any(named: 'gameMode'),
            )).called(1);
      },
    );

    blocTest<GameBloc, GameState>(
      'PuzzleGenerationException: GameLoading → GameError yaymalı',
      build: () {
        when(() => mockGeneratePuzzle(
              gridSize:   any(named: 'gridSize'),
              difficulty: any(named: 'difficulty'),
              seed:       any(named: 'seed'),
              gameMode:   any(named: 'gameMode'),
            )).thenThrow(const PuzzleGenerationException());
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const StartGame(gridSize: 4, difficulty: TakuzuDifficulty.easy)),
      expect: () => [
        isA<GameLoading>(),
        isA<GameError>(),
      ],
    );

    blocTest<GameBloc, GameState>(
      'beklenmedik hata: GameLoading → GameError yaymalı',
      build: () {
        when(() => mockGeneratePuzzle(
              gridSize:   any(named: 'gridSize'),
              difficulty: any(named: 'difficulty'),
              seed:       any(named: 'seed'),
              gameMode:   any(named: 'gameMode'),
            )).thenThrow(Exception('Beklenmedik hata'));
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const StartGame(gridSize: 4, difficulty: TakuzuDifficulty.easy)),
      expect: () => [
        isA<GameLoading>(),
        isA<GameError>(),
      ],
    );
  });

  // ── TimerTicked ────────────────────────────────────────────────────────

  group('TimerTicked', () {
    blocTest<GameBloc, GameState>(
      'elapsed süresini 1 saniye artırmalı',
      build: buildBloc,
      seed: () => GameInProgress(session: baseSession),
      act: (bloc) => bloc.add(const TimerTicked()),
      expect: () => [
        isA<GameInProgress>().having(
          (s) => s.session.elapsed,
          'elapsed',
          equals(const Duration(seconds: 1)),
        ),
      ],
    );

    blocTest<GameBloc, GameState>(
      'GameInProgress değilse state değişmemeli',
      build:  buildBloc,
      seed:   () => const GameInitial(),
      act:    (bloc) => bloc.add(const TimerTicked()),
      expect: () => <GameState>[],
    );

    blocTest<GameBloc, GameState>(
      'art arda iki TimerTicked 2 saniye eklenmeli',
      build: buildBloc,
      seed: () => GameInProgress(session: baseSession),
      act: (bloc) {
        bloc.add(const TimerTicked());
        bloc.add(const TimerTicked());
      },
      expect: () => [
        isA<GameInProgress>().having(
          (s) => s.session.elapsed.inSeconds, 'elapsed 1s', equals(1),
        ),
        isA<GameInProgress>().having(
          (s) => s.session.elapsed.inSeconds, 'elapsed 2s', equals(2),
        ),
      ],
    );
  });

  // ── UndoRequested ──────────────────────────────────────────────────────

  group('UndoRequested', () {
    blocTest<GameBloc, GameState>(
      'önceki tahta yeniden yüklenmiş olmalı',
      build: buildBloc,
      seed: () {
        final prevBoard = Board.empty(4).setCell(0, 0, const Cell(value: 1));
        return GameInProgress(
          session: baseSession.copyWith(undoStack: [prevBoard]),
        );
      },
      act: (bloc) => bloc.add(const UndoRequested()),
      expect: () => [
        isA<GameInProgress>().having(
          (s) => s.session.board.cellAt(0, 0).value,
          'geri yüklenen hücre',
          equals(1),
        ),
      ],
      verify: (bloc) {
        final state = bloc.state as GameInProgress;
        expect(state.session.undoStack, isEmpty);
        expect(state.session.undoCount, equals(1));
      },
    );

    blocTest<GameBloc, GameState>(
      'undoStack boşsa state değişmemeli',
      build:  buildBloc,
      seed:   () => GameInProgress(session: baseSession), // undoStack: []
      act:    (bloc) => bloc.add(const UndoRequested()),
      expect: () => <GameState>[],
    );
  });

  // ── BoardReset ─────────────────────────────────────────────────────────

  group('BoardReset', () {
    blocTest<GameBloc, GameState>(
      'verilen hücreler korunmalı, oyuncu hücreleri temizlenmeli',
      build: buildBloc,
      seed: () {
        var board = Board.empty(4);
        board = board.setCell(0, 0, const Cell(value: 1, isGiven: true)); // verilmiş
        board = board.setCell(0, 1, const Cell(value: 0));                // oyuncu
        return GameInProgress(session: baseSession.copyWith(board: board));
      },
      act: (bloc) => bloc.add(const BoardReset()),
      expect: () => [isA<GameInProgress>()],
      verify: (bloc) {
        final state = bloc.state as GameInProgress;
        final board = state.session.board;
        expect(board.cellAt(0, 0).value, equals(1),   reason: 'Verilmiş hücre korunmalı');
        expect(board.cellAt(0, 0).isGiven, isTrue,    reason: 'isGiven korunmalı');
        expect(board.cellAt(0, 1).isEmpty, isTrue,    reason: 'Oyuncu hücresi temizlenmeli');
      },
    );

    blocTest<GameBloc, GameState>(
      'BoardReset oyuncu hücreli tahtada değişiklik yaymalı ve undoStack temizlenmeli',
      build: buildBloc,
      seed: () {
        // Board a oyuncu hücresi ekle — reset sonrası board değişmeli
        var board = Board.empty(4);
        board = board.setCell(1, 1, const Cell(value: 1));
        final prev = Board.empty(4);
        return GameInProgress(
          session: baseSession.copyWith(board: board, undoStack: [prev]),
        );
      },
      act: (bloc) => bloc.add(const BoardReset()),
      expect: () => [isA<GameInProgress>()],
      verify: (bloc) {
        final state = bloc.state as GameInProgress;
        expect(state.session.board.cellAt(1, 1).isEmpty, isTrue,
            reason: 'Oyuncu hücresi temizlenmeli');
        expect(state.session.undoStack, isEmpty,
            reason: 'undoStack temizlenmeli');
      },
    );
  });

  // ── GamePaused / GameResumed ───────────────────────────────────────────

  group('GamePaused ve GameResumed', () {
    blocTest<GameBloc, GameState>(
      'GamePaused state yaymamalı',
      build:  buildBloc,
      seed:   () => GameInProgress(session: baseSession),
      act:    (bloc) => bloc.add(const GamePaused()),
      expect: () => <GameState>[],
    );

    blocTest<GameBloc, GameState>(
      'GameResumed GameInProgress değilse state yaymamalı',
      build:  buildBloc,
      seed:   () => const GameInitial(),
      act:    (bloc) => bloc.add(const GameResumed()),
      expect: () => <GameState>[],
    );
  });

  // ── HintRequested ──────────────────────────────────────────────────────

  group('HintRequested', () {
    const testHint = HintData(
      row: 0, col: 2, value: 1, message: 'Test ipucu',
    );

    blocTest<GameBloc, GameState>(
      'stage 0: ipucu üretilip hintStage=1 ayarlanmalı',
      build: () {
        when(() => mockGetHint(any())).thenAnswer((_) async => testHint);
        return buildBloc();
      },
      seed: () => GameInProgress(session: baseSession),
      act: (bloc) => bloc.add(const HintRequested()),
      expect: () => [
        isA<GameInProgress>().having(
          (s) => s.session.hintStage, 'hintStage', equals(1),
        ),
      ],
      verify: (bloc) {
        final state = bloc.state as GameInProgress;
        expect(state.session.activeHint, equals(testHint));
        expect(state.session.hintsUsed, equals(1));
      },
    );

    blocTest<GameBloc, GameState>(
      'stage 1 → hintStage=2 ye geçmeli',
      build: buildBloc,
      seed: () => GameInProgress(
        session: baseSession.copyWith(
          activeHint: testHint,
          hintStage: 1,
        ),
      ),
      act: (bloc) => bloc.add(const HintRequested()),
      expect: () => [
        isA<GameInProgress>().having(
          (s) => s.session.hintStage, 'hintStage', equals(2),
        ),
      ],
    );

    blocTest<GameBloc, GameState>(
      'stage 2: ipucu değerini tahtaya yerleştirmeli',
      build: () {
        when(() => mockCheckCompletion(any())).thenAnswer((_) async => false);
        return buildBloc();
      },
      seed: () => GameInProgress(
        session: baseSession.copyWith(
          activeHint: testHint, // row=0, col=2, value=1
          hintStage: 2,
        ),
      ),
      act: (bloc) => bloc.add(const HintRequested()),
      expect: () => [isA<GameInProgress>()],
      verify: (bloc) {
        final state  = bloc.state as GameInProgress;
        final board  = state.session.board;
        expect(board.cellAt(0, 2).value, equals(1));
        expect(board.cellAt(0, 2).isGiven, isTrue);
        expect(state.session.activeHint, isNull);
        expect(state.session.hintStage, equals(0));
      },
    );

    blocTest<GameBloc, GameState>(
      'getHint null döndürdüğünde state değişmemeli',
      build: () {
        when(() => mockGetHint(any())).thenAnswer((_) async => null);
        return buildBloc();
      },
      seed: () => GameInProgress(session: baseSession),
      act: (bloc) => bloc.add(const HintRequested()),
      expect: () => <GameState>[],
    );

    blocTest<GameBloc, GameState>(
      'hata ipucu (isError=true) stage 2 ye atlayıp hintsUsed artırmamalı',
      build: () {
        const errorHint = HintData(
          row: 0, col: 0,
          message: 'Yanlış hücre var',
          level: HintLevel.error,
        );
        when(() => mockGetHint(any())).thenAnswer((_) async => errorHint);
        return buildBloc();
      },
      seed: () => GameInProgress(session: baseSession),
      act: (bloc) => bloc.add(const HintRequested()),
      expect: () => [
        isA<GameInProgress>().having(
          (s) => s.session.hintStage, 'hintStage', equals(2),
        ),
      ],
      verify: (bloc) {
        final state = bloc.state as GameInProgress;
        expect(state.session.hintsUsed, equals(0), reason: 'Hata ipucu ceza içermemeli');
      },
    );
  });
}
