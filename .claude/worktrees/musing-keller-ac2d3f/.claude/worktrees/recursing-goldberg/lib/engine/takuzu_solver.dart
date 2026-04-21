import 'package:binarix/engine/plus_constraints.dart';
import 'package:binarix/engine/takuzu_board.dart';

/// Solves a Takuzu board using forward checking and MRV heuristics.
class TakuzuSolver {
  int _solutionCount = 0;
  int _iterations = 0;
  int _maxIterations = 2000000;
  TakuzuBoard? _solution;
  bool _uniqueOnly = true;
  PlusConstraints? _constraints;
  final List<(int, int)> _emptyCells = [];

  int _getMaxIterations(int size) {
    if (size <= 8) return 500000;
    if (size <= 10) return 1000000;
    if (size <= 12) return 3000000;
    return 10000000; // 14×14
  }

  /// Main solving method.
  TakuzuSolveResult solve(
    TakuzuBoard board, {
    bool uniqueOnly = true,
    PlusConstraints? constraints,
  }) {
    _solutionCount = 0;
    _iterations = 0;
    _solution = null;
    _uniqueOnly = uniqueOnly;
    _constraints = constraints;
    _maxIterations = _getMaxIterations(board.size);

    // Collect empty cells
    _emptyCells.clear();
    for (int r = 0; r < board.size; r++) {
      for (int c = 0; c < board.size; c++) {
        if (board.get(r, c) == -1) _emptyCells.add((r, c));
      }
    }

    final copy = TakuzuBoard.from(board);
    _backtrack(copy);

    return TakuzuSolveResult(
      solution: _solution,
      solvable: _solutionCount >= 1,
      isUnique: _solutionCount == 1,
      iterations: _iterations,
      hitIterationLimit: _iterations >= _maxIterations,
    );
  }

  void _backtrack(TakuzuBoard board) {
    final limit = _uniqueOnly ? 2 : 1;
    if (_solutionCount >= limit || _iterations >= _maxIterations) return;
    _iterations++;

    final filledByProp = <(int, int)>[];
    if (!_propagateManaged(board, filledByProp)) {
      // Conflict – revert propagated cells
      for (final cell in filledByProp.reversed) {
        board.clear(cell.$1, cell.$2);
        _emptyCells.add(cell);
      }
      return;
    }

    if (board.isFull) {
      if (board.isValid()) {
        _solutionCount++;
        if (_solutionCount == 1) _solution = TakuzuBoard.from(board);
      }
      for (final cell in filledByProp.reversed) {
        board.clear(cell.$1, cell.$2);
        _emptyCells.add(cell);
      }
      return;
    }

    final cell = _selectCell(board);
    if (cell == null) {
      for (final cell in filledByProp.reversed) {
        board.clear(cell.$1, cell.$2);
        _emptyCells.add(cell);
      }
      return;
    }

    final (row, col) = cell;
    final removeIdx = _emptyCells.indexOf(cell);
    if (removeIdx != -1) {
      _emptyCells[removeIdx] = _emptyCells.last;
      _emptyCells.removeLast();
    }

    for (final val in [0, 1]) {
      if (_isLegalAt(board, row, col, val)) {
        board.set(row, col, val);
        _backtrack(board);
        board.clear(row, col);
        if (_solutionCount >= 2 || _iterations >= _maxIterations) break;
      }
    }

    _emptyCells.add(cell);
    for (final filled in filledByProp.reversed) {
      board.clear(filled.$1, filled.$2);
      _emptyCells.add(filled);
    }
  }

  /// Constraint propagation – fills cells that have only one legal value.
  bool _propagateManaged(TakuzuBoard board, List<(int, int)> filledByProp) {
    bool changed = true;
    while (changed) {
      changed = false;
      for (int i = _emptyCells.length - 1; i >= 0; i--) {
        final (r, c) = _emptyCells[i];
        final forced = _forceValue(board, r, c);
        if (forced == -1) return false; // contradiction
        if (forced != null) {
          board.set(r, c, forced);
          filledByProp.add((r, c));
          _emptyCells.removeAt(i);
          changed = true;
        }
      }
    }
    return true;
  }

  /// Returns the only possible value for (row, col), or null if both are legal,
  /// or -1 if none (contradiction).
  int? _forceValue(TakuzuBoard board, int row, int col) {
    final can0 = _isLegalAt(board, row, col, 0);
    final can1 = _isLegalAt(board, row, col, 1);
    if (!can0 && !can1) return -1;
    if (!can0) return 1;
    if (!can1) return 0;
    return null;
  }

  /// Checks whether placing [val] at (row, col) violates any rule.
  bool _isLegalAt(TakuzuBoard board, int row, int col, int val) {
    board.set(row, col, val);
    final half = board.size ~/ 2;

    // Triple check
    if (board.rowHasTriple(row) || board.colHasTriple(col)) {
      board.clear(row, col);
      return false;
    }

    // Balance check
    if (board.rowOnesCount(row) > half ||
        (board.rowFilledCount(row) - board.rowOnesCount(row)) > half) {
      board.clear(row, col);
      return false;
    }
    if (board.colOnesCount(col) > half ||
        (board.colFilledCount(col) - board.colOnesCount(col)) > half) {
      board.clear(row, col);
      return false;
    }

    // Uniqueness check (only if row/column is full)
    if (board.rowFilledCount(row) == board.size && board.hasRowDuplicates()) {
      board.clear(row, col);
      return false;
    }
    if (board.colFilledCount(col) == board.size && board.hasColDuplicates()) {
      board.clear(row, col);
      return false;
    }

    // Plus constraints
    if (_constraints != null && !_constraints!.isEmpty) {
      if (!_constraints!.checkCell(board, row, col)) {
        board.clear(row, col);
        return false;
      }
    }

    board.clear(row, col);
    return true;
  }

  /// MRV heuristic: returns the empty cell with the fewest legal values.
  (int, int)? _selectCell(TakuzuBoard board) {
    if (_emptyCells.isEmpty) return null;
    (int, int)? best;
    int minOptions = 3;

    for (final cell in _emptyCells) {
      int opts = 0;
      if (_isLegalAt(board, cell.$1, cell.$2, 0)) opts++;
      if (_isLegalAt(board, cell.$1, cell.$2, 1)) opts++;
      if (opts < minOptions) {
        minOptions = opts;
        best = cell;
        if (minOptions == 1) return best;
      }
    }
    return best;
  }
}

/// Result of a solving attempt.
class TakuzuSolveResult {
  final TakuzuBoard? solution;
  final bool solvable;
  final bool isUnique;
  final int iterations;
  final bool hitIterationLimit;

  const TakuzuSolveResult({
    required this.solution,
    required this.solvable,
    required this.isUnique,
    required this.iterations,
    this.hitIterationLimit = false,
  });
}