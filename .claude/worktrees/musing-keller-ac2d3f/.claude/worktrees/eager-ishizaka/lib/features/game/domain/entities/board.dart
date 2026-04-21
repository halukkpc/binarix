import 'package:equatable/equatable.dart';

import 'package:binarix/features/game/domain/entities/cell.dart';

/// Domain katmanında Takuzu tahtası — 2D `Cell` listesi.
///
/// Değişmez (immutable). Her güncelleme [copyWith] ile yeni
/// instance üretir. Engine katmanıyla arasındaki köprüyü
/// repository implemente eder.
class Board extends Equatable {
  final int         size;
  final List<List<Cell>> cells;

  const Board({
    required this.size,
    required this.cells,
  });

  /// Boş tahta fabrikası.
  factory Board.empty(int size) => Board(
        size:  size,
        cells: List.generate(
          size,
          (_) => List.generate(size, (_) => const Cell()),
          growable: false,
        ),
      );

  Cell cellAt(int row, int col) => cells[row][col];

  Board setCell(int row, int col, Cell cell) {
    final newCells = [
      for (int r = 0; r < size; r++)
        [
          for (int c = 0; c < size; c++)
            (r == row && c == col) ? cell : cells[r][c],
        ],
    ];
    return Board(size: size, cells: newCells);
  }

  bool get isFull => cells.every(
        (row) => row.every((cell) => !cell.isEmpty),
      );

  @override
  List<Object?> get props => [size, cells];
}
