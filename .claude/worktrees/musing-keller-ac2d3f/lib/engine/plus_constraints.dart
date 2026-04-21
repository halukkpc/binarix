import 'package:binarix/engine/takuzu_board.dart';

/// Types of binary constraints between two cells.
enum ConstraintType {
  equal,      // Values must be the same
  different,  // Values must be different
}

/// A single constraint between two cells.
class PlusConstraint {
  final int row1, col1, row2, col2;
  final ConstraintType type;

  const PlusConstraint({
    required this.row1,
    required this.col1,
    required this.row2,
    required this.col2,
    required this.type,
  });

  /// Returns true if the constraint is between two cells in the same row.
  bool get isHorizontal => row1 == row2 && (col2 - col1).abs() == 1;

  /// Returns true if the constraint is between two cells in the same column.
  bool get isVertical => col1 == col2 && (row2 - row1).abs() == 1;
}

/// Collection of constraints for a Binarix+ puzzle.
class PlusConstraints {
  final List<PlusConstraint> constraints;

  /// Empty constraints instance.
  static const PlusConstraints empty = PlusConstraints._internal([]);

  /// Creates a new constraints collection.
  const PlusConstraints(this.constraints);

  /// Private constructor for empty instance.
  const PlusConstraints._internal(this.constraints);

  /// Returns the list of constraints (alias for compatibility).
  List<PlusConstraint> get items => constraints;

  /// Returns true if there are no constraints.
  bool get isEmpty => constraints.isEmpty;

  /// Checks whether assigning a value to (row,col) violates any constraint.
  bool checkCell(TakuzuBoard board, int row, int col) {
    final value = board.get(row, col);
    if (value == -1) return true; // Empty cell, no violation yet

    for (final c in constraints) {
      // Check if this constraint involves the cell
      if (c.row1 == row && c.col1 == col) {
        final other = board.get(c.row2, c.col2);
        if (other != -1) {
          if (c.type == ConstraintType.equal && other != value) return false;
          if (c.type == ConstraintType.different && other == value) return false;
        }
      } else if (c.row2 == row && c.col2 == col) {
        final other = board.get(c.row1, c.col1);
        if (other != -1) {
          if (c.type == ConstraintType.equal && other != value) return false;
          if (c.type == ConstraintType.different && other == value) return false;
        }
      }
    }
    return true;
  }
}