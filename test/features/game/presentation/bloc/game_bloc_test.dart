// ignore_for_file: undefined_method, invocation_of_non_function_expression
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';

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
    registerFallbackValue(FakeBoard());
    registerFallbackValue(FakeGameSession());
    registerFallbackValue(TakuzuDifficulty.easy);
    registerFallbackValue(GameMode.classic);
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
      board: Board.empty(4),
      solution: Board.empty(4),
      difficulty: TakuzuDifficulty.easy,
      gridSize: 4,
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
      act: (bloc) => bloc.add(const StartGame(gridSize: 4, difficulty: TakuzuDifficulty.easy)),
      expect: () => [
        isA<GameLoading>(),
        isA<GameInProgress>().having((s) => s.session, 'session', session),
      ],
      verify: (_) {
        verify(() => mockGeneratePuzzle(
              gridSize: 4,
              difficulty: TakuzuDifficulty.easy,
              seed: any(named: 'seed'),
              gameMode: any(named: 'gameMode'),
            )).called(1);
      },
    );
  });
}
