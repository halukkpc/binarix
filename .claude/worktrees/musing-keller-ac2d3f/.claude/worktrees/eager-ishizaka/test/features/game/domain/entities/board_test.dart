import 'package:flutter_test/flutter_test.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/cell.dart';

void main() {
  group('Board Entity', () {
    test('Board.empty() doğru boyutta boş bir tahta döndürmeli', () {
      const size = 6;
      final board = Board.empty(size);

      expect(board.size, size);
      expect(board.cells.length, size);
      expect(board.cells.first.length, size);

      for (var row in board.cells) {
        for (var cell in row) {
          expect(cell.isEmpty, isTrue);
          expect(cell.isGiven, isFalse);
          expect(cell.hasViolation, isFalse);
        }
      }
    });

    test('setCell() methodu orijinal tahtayı değiştirmeden yeni kopya dönmeli', () {
      final board = Board.empty(4);
      const newCell = Cell(value: 1, isGiven: true);
      
      final updatedBoard = board.setCell(0, 0, newCell);

      // Orijinal hücre değişmemeli
      expect(board.cellAt(0, 0).isEmpty, isTrue);
      // Yeni tahta güncellenmiş olmalı
      expect(updatedBoard.cellAt(0, 0).value, 1);
      expect(updatedBoard.cellAt(0, 0).isGiven, isTrue);
    });

    test('isFull property si tüm hücreler doluysa true dönmeli', () {
      var board = Board.empty(4);
      expect(board.isFull, isFalse);

      for (int r = 0; r < 4; r++) {
        for (int c = 0; c < 4; c++) {
          board = board.setCell(r, c, const Cell(value: 1));
        }
      }

      expect(board.isFull, isTrue);
    });
  });
}
