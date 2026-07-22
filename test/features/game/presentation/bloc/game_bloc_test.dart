// ignore_for_file: undefined_method, invocation_of_non_function_expression
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';

import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/usecases/calculate_score.dart';
import 'package:binarix/features/game/domain/usecases/check_completion.dart';
import 'package:binarix/features/game/domain/usecases/generate_puzzle.dart';
import 'package:binarix/features/game/domain/usecases/get_hint.dart';
import 'package:binarix/features/game/domain/usecases/validate_move.dart';
import 'package:binarix/features/game/domain/usecases/load_saved_session.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/game/presentation/bloc/game_bloc.dart';
import 'package:binarix/features/game/presentation/bloc/game_event.dart';
import 'package:binarix/features/game/presentation/bloc/game_state.dart';

class MockGeneratePuzzle extends Mock implements GeneratePuzzle {}
class MockValidateMove extends Mock implements ValidateMove {}
class MockCheckCompletion extends Mock implements CheckCompletion {}
class MockGetHint extends Mock implements GetHint {}
class MockCalculateScore extends Mock implements CalculateScore {}
class MockLoadSavedSession extends Mock implements LoadSavedSession {}
class MockGameRepository extends Mock implements GameRepository {}
class FakeBoard extends Fake implements Board {}
class FakeGameSession extends Fake implements GameSession {}

void main() {
  late MockGeneratePuzzle mockGeneratePuzzle;
  late MockValidateMove mockValidateMove;
  late MockCheckCompletion mockCheckCompletion;
  late MockGetHint mockGetHint;
  late MockCalculateScore mockCalculateScore;
  late MockLoadSavedSession mockLoadSavedSession;
  late MockGameRepository mockGameRepository;

  setUpAll(() {
    // AudioService, just_audio üzerinden platform kanallarına dokunuyor;
    // binding olmadan singleton'ın oluşturulması bile assert fırlatır.
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(FakeBoard());
    registerFallbackValue(FakeGameSession());
    registerFallbackValue(TakuzuDifficulty.easy);
    registerFallbackValue(GameMode.classic);
    // Test ortamında platform ses kanalı yok — sessize al.
    AudioService.instance.setEnabled(false);
  });

  setUp(() {
    mockGeneratePuzzle = MockGeneratePuzzle();
    mockValidateMove = MockValidateMove();
    mockCheckCompletion = MockCheckCompletion();
    mockGetHint = MockGetHint();
    mockCalculateScore = MockCalculateScore();
    mockLoadSavedSession = MockLoadSavedSession();
    mockGameRepository = MockGameRepository();
  });

  GameBloc buildBloc() {
    return GameBloc(
      generatePuzzle: mockGeneratePuzzle,
      validateMove: mockValidateMove,
      checkCompletion: mockCheckCompletion,
      getHint: mockGetHint,
      calculateScore: mockCalculateScore,
      loadSavedSession: mockLoadSavedSession,
      repository: mockGameRepository,
    );
  }

  group('GameBloc', () {
    final session = GameSession(
      board: Board.empty(6),
      solution: Board.empty(6),
      difficulty: TakuzuDifficulty.easy,
      gridSize: 6,
    );

    blocTest<GameBloc, GameState>(
      'StartGame tetiklendiğinde GameLoading ve ardından GameInProgress yayılmalı',
      build: () {
        when(() => mockGeneratePuzzle(
              gridSize: any(named: 'gridSize'),
              difficulty: any(named: 'difficulty'),
              seed: any(named: 'seed'),
              gameMode: any(named: 'gameMode'),
            )).thenAnswer((_) async => session);
        return buildBloc();
      },
      act: (bloc) => bloc.add(const StartGame(gridSize: 6, difficulty: TakuzuDifficulty.easy)),
      expect: () => [
        isA<GameLoading>(),
        isA<GameInProgress>().having((s) => s.session, 'session', session),
      ],
      verify: (_) {
        verify(() => mockGeneratePuzzle(
              gridSize: 6,
              difficulty: TakuzuDifficulty.easy,
              seed: any(named: 'seed'),
              gameMode: any(named: 'gameMode'),
            )).called(1);
      },
    );

    int filledCount(Board board) {
      var count = 0;
      for (final row in board.cells) {
        for (final cell in row) {
          if (!cell.isEmpty) count++;
        }
      }
      return count;
    }

    blocTest<GameBloc, GameState>(
      'maxUndoSteps aşıldıktan sonra undo, en YENİ hamleleri adım adım geri almalı',
      build: () {
        when(() => mockValidateMove(
              board: any(named: 'board'),
              row:   any(named: 'row'),
              col:   any(named: 'col'),
              value: any(named: 'value'),
            )).thenAnswer((_) async => true);
        when(() => mockCheckCompletion(any())).thenAnswer((_) async => false);
        return buildBloc();
      },
      seed: () => GameInProgress(session: session),
      act: (bloc) async {
        // 6x6 tahtada maxUndoSteps'ten (30) fazla hamle yap: 35 farklı hücre.
        const tapCount = AppConstants.maxUndoSteps + 5;
        for (var i = 0; i < tapCount; i++) {
          bloc.add(CellTapped(row: i ~/ 6, col: i % 6));
          // Her event'in işlenmesini bekle ki undo stack sıralı dolsun.
          await Future<void>.delayed(Duration.zero);
        }
        bloc.add(const UndoRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const UndoRequested());
      },
      verify: (bloc) {
        final s = (bloc.state as GameInProgress).session;
        // 35 hamle - 2 undo = 33 dolu hücre kalmalı. Eski hatada ikinci
        // undo, yığının donmuş en eski kaydına (28 dolu hücre) zıplıyordu.
        expect(filledCount(s.board), AppConstants.maxUndoSteps + 5 - 2);
        expect(s.undoCount, 2);
        expect(s.undoStack.length, AppConstants.maxUndoSteps - 2);
      },
    );
  });
}
