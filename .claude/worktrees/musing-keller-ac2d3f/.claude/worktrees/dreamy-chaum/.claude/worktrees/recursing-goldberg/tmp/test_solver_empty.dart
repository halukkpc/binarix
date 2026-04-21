import 'package:flutter/foundation.dart';
import 'package:binarix/engine/takuzu_board.dart';
import 'package:binarix/engine/takuzu_solver.dart';

void main() {
  final sizes = [8, 10, 12, 14];
  final solver = TakuzuSolver();

  for (final size in sizes) {
    debugPrint('Testing solver for empty ${size}x$size...');
    final board = TakuzuBoard(size);
    final sw = Stopwatch()..start();
    final result = solver.solve(board, uniqueOnly: false);
    sw.stop();

    if (result.solvable) {
      debugPrint('  Solvable: true, Time: ${sw.elapsed}, Iterations: ${result.iterations}');
    } else {
      debugPrint('  Solvable: false (?!), Time: ${sw.elapsed}');
    }
  }
}
