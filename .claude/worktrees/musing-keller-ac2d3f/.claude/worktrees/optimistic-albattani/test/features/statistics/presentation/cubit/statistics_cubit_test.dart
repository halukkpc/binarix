import 'package:bloc_test/bloc_test.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/statistics/domain/usecases/get_all_scores.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetAllScores extends Mock implements GetAllScores {}

void main() {
  late MockGetAllScores mockGetAllScores;
  late StatisticsCubit cubit;

  setUp(() {
    mockGetAllScores = MockGetAllScores();
    cubit = StatisticsCubit(mockGetAllScores);
  });

  tearDown(() {
    cubit.close();
  });

  final tScoreRecords = [
    ScoreRecord(
      gridSize: 10,
      difficulty: 'medium',
      duration: const Duration(seconds: 100),
      score: 1000,
      stars: 3,
      createdAt: DateTime.now(),
    ),
  ];

  test('initial state should be StatisticsInitial', () {
    expect(cubit.state, StatisticsInitial());
  });

  blocTest<StatisticsCubit, StatisticsState>(
    'should emit [Loading, Loaded] when scores are fetched successfully',
    build: () {
      when(() => mockGetAllScores()).thenAnswer((_) async => tScoreRecords);
      return cubit;
    },
    act: (cubit) => cubit.loadScores(),
    expect: () => [
      StatisticsLoading(),
      StatisticsLoaded(tScoreRecords),
    ],
  );

  blocTest<StatisticsCubit, StatisticsState>(
    'should emit [Loading, Error] when fetching scores fails',
    build: () {
      when(() => mockGetAllScores()).thenThrow(Exception('Server error'));
      return cubit;
    },
    act: (cubit) => cubit.loadScores(),
    expect: () => [
      StatisticsLoading(),
      const StatisticsError('Exception: Server error'),
    ],
  );
}
