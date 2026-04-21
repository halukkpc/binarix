import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/game/domain/usecases/validate_move.dart';

class MockGameRepository extends Mock implements GameRepository {}
class FakeBoard extends Fake implements Board {}

void main() {
  late ValidateMove usecase;
  late MockGameRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(FakeBoard());
  });

  setUp(() {
    mockRepository = MockGameRepository();
    usecase = ValidateMove(mockRepository);
  });

  test('geçerli bir hamle için repository true döndürdüğünde true dönmeli', () async {
    // Arrange
    final board = Board.empty(6);
    when(() => mockRepository.isValidMove(
          board: any(named: 'board'),
          row: any(named: 'row'),
          col: any(named: 'col'),
          value: any(named: 'value'),
        )).thenAnswer((_) async => true);

    // Act
    final result = await usecase(board: board, row: 0, col: 0, value: 1);

    // Assert
    expect(result, true);
    verify(() => mockRepository.isValidMove(
          board: board,
          row: 0,
          col: 0,
          value: 1,
        )).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('geçersiz hamle için repository false döndürdüğünde false dönmeli', () async {
    // Arrange
    final board = Board.empty(4);
    when(() => mockRepository.isValidMove(
          board: any(named: 'board'),
          row: any(named: 'row'),
          col: any(named: 'col'),
          value: any(named: 'value'),
        )).thenAnswer((_) async => false);

    // Act
    final result = await usecase(board: board, row: 1, col: 1, value: 0);

    // Assert
    expect(result, false);
    verify(() => mockRepository.isValidMove(
          board: board,
          row: 1,
          col: 1,
          value: 0,
        )).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}
