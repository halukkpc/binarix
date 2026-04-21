import 'package:flutter/foundation.dart';
import 'package:binarix/engine/takuzu_board.dart';

const seeds = {
  4: [[1,0,0,1],[0,1,1,0],[1,1,0,0],[0,0,1,1]],
  6: [[0,1,0,1,1,0],[1,0,1,0,0,1],[0,1,1,0,1,0],[1,0,0,1,0,1],[1,1,0,0,1,0],[0,0,1,1,0,1]],
  8: [[1,0,1,0,1,1,0,0],[0,1,0,1,0,0,1,1],[1,1,0,0,1,0,1,0],[0,0,1,1,0,1,0,1],[0,1,1,0,1,0,1,0],[1,0,0,1,0,1,0,1],[0,1,0,1,0,1,1,0],[1,0,1,0,1,0,0,1]],
  10: [[0,1,0,1,0,1,1,0,1,0],[1,0,1,0,1,0,0,1,0,1],[0,1,0,1,1,0,1,0,0,1],[1,0,1,0,0,1,0,1,1,0],[0,1,1,0,1,0,0,1,1,0],[1,0,0,1,0,1,1,0,0,1],[0,1,1,0,0,1,1,0,1,0],[1,0,0,1,1,0,0,1,0,1],[1,0,1,0,1,0,1,0,0,1],[0,1,0,1,0,1,0,1,1,0]],
  12: [[1,1,0,0,1,0,1,0,1,1,0,0],[0,0,1,1,0,1,0,1,0,0,1,1],[1,0,1,1,0,0,1,1,0,0,1,0],[0,1,0,0,1,1,0,0,1,1,0,1],[1,1,0,1,0,1,0,1,1,0,0,1],[0,0,1,0,1,0,1,0,0,1,1,0],[0,1,1,0,0,1,1,0,1,0,1,0],[1,0,0,1,1,0,0,1,0,1,0,1],[0,1,0,1,1,0,0,1,1,0,1,0],[1,0,1,0,0,1,1,0,0,1,0,1],[0,1,0,1,0,1,0,1,0,1,1,0],[1,0,1,0,1,0,1,0,1,0,0,1]],
  14: [[1,1,0,0,1,0,1,0,1,1,0,0,1,0],[0,0,1,1,0,1,0,1,0,0,1,1,0,1],[1,0,1,1,0,0,1,1,0,0,1,0,1,0],[0,1,0,0,1,1,0,0,1,1,0,1,0,1],[1,1,0,1,0,1,0,1,1,0,0,1,0,0],[0,0,1,0,1,0,1,0,0,1,1,0,1,1],[0,1,1,0,0,1,1,0,1,0,1,0,1,0],[1,0,0,1,1,0,0,1,0,1,0,1,0,1],[0,1,0,1,1,0,0,1,1,0,1,0,0,1],[1,0,1,0,0,1,1,0,0,1,0,1,1,0],[0,1,0,1,0,1,0,1,0,1,1,0,0,1],[1,0,1,0,1,0,1,0,1,0,0,1,1,0],[1,0,1,1,0,1,0,0,1,1,0,0,1,0],[0,1,0,0,1,0,1,1,0,0,1,1,0,1]],
};

void main() {
  for (final entry in seeds.entries) {
    final size = entry.key;
    final raw  = entry.value;
    final board = TakuzuBoard(size);
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        board.set(r, c, raw[r][c]);
      }
    }

    final issues = <String>[];

    for (int i = 0; i < size; i++) {
      if (board.rowHasTriple(i)) { issues.add('R$i triple'); }
      if (board.colHasTriple(i)) { issues.add('C$i triple'); }
      if (!board.rowBalanced(i)) { issues.add('R$i unbalanced'); }
      if (!board.colBalanced(i)) { issues.add('C$i unbalanced'); }
    }
    if (board.hasRowDuplicates()) {
      for (int i = 0; i < size; i++) {
        for (int j = i + 1; j < size; j++) {
          if (board.rowFilled(i) == board.rowFilled(j) &&
              board.rowBits(i) == board.rowBits(j)) {
            issues.add('R$i==R$j');
          }
        }
      }
    }
    if (board.hasColDuplicates()) {
      for (int i = 0; i < size; i++) {
        for (int j = i + 1; j < size; j++) {
          if (board.colFilled(i) == board.colFilled(j) &&
              board.colBits(i) == board.colBits(j)) {
            issues.add('C$i==C$j');
          }
        }
      }
    }

    if (issues.isEmpty) {
      debugPrint('${size}x$size: ✓ GEÇERLİ');
    } else {
      debugPrint('${size}x$size: ✗ GEÇERSİZ  →  ${issues.join(", ")}');
    }
  }
}
