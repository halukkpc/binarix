import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/statistics/domain/usecases/get_scores.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGameRepository extends Mock implements GameRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(TakuzuDifficulty.medium);
  });

  late MockGameRepository mockRepository;
  late GetScores usecase;

  setUp(() {
    mockRepository = MockGameRepository();
    usecase = GetScores(mockRepository);
  });

  final tScoreRecords = [
    ScoreRecord(
      gridSize: 10,
      difficulty: 'medium',
      duration: const Duration(seconds: 120),
      score: 500,
      stars: 3,
      createdAt: DateTime.now(),
    ),
  ];

  test('should get scores from the repository', () async {
    // arrange
    when(() => mockRepository.getScores(
          gridSize: any(named: 'gridSize'),
          difficulty: any(named: 'difficulty'),
        )).thenAnswer((_) async => tScoreRecords);

    // act
    final result = await usecase(
      gridSize: 10,
      difficulty: TakuzuDifficulty.medium,
    );

    // assert
    expect(result, tScoreRecords);
    verify(() => mockRepository.getScores(
          gridSize: 10,
          difficulty: TakuzuDifficulty.medium,
        )).called(1);
  });
}
