import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/line_violation.dart';

/// Tahtanın tamamını tarar; her ihlalli satır/sütun için bir [LineViolation]
/// döndürür. Bir hat birden fazla kuralı ihlal ediyorsa yalnızca en
/// belirleyici olanı (ardışık > dengesizlik > tekrar) raporlanır.
List<LineViolation> scanBoardViolations(Board board) {
  final n = board.size;
  final violations = <LineViolation>[];

  for (int i = 0; i < n; i++) {
    final v = _checkLine(board, i, isRow: true, n: n);
    if (v != null) violations.add(v);
  }
  for (int i = 0; i < n; i++) {
    final v = _checkLine(board, i, isRow: false, n: n);
    if (v != null) violations.add(v);
  }

  return violations;
}

LineViolation? _checkLine(Board board, int index, {required bool isRow, required int n}) {
  final values = List<int?>.generate(
    n,
    (i) => (isRow ? board.cellAt(index, i) : board.cellAt(i, index)).value,
  );

  // 1. Ardışık 3 kontrolü — kısmen dolu hatlarda da geçerli.
  for (int i = 0; i <= n - 3; i++) {
    final a = values[i], b = values[i + 1], c = values[i + 2];
    if (a != null && a == b && b == c) {
      return LineViolation(isRow: isRow, index: index, kind: ViolationKind.consecutive, value: a);
    }
  }

  final isFull = values.every((v) => v != null);
  if (!isFull) return null;

  // 2. Denge kontrolü — sadece tam dolu hatlarda anlamlı.
  final ones = values.where((v) => v == 1).length;
  if (ones != n ~/ 2) {
    return LineViolation(isRow: isRow, index: index, kind: ViolationKind.imbalance);
  }

  // 3. Tekrar kontrolü — aynı yönelimdeki diğer tam dolu hatlarla kıyasla.
  for (int other = 0; other < n; other++) {
    if (other == index) continue;

    final otherValues = List<int?>.generate(
      n,
      (i) => (isRow ? board.cellAt(other, i) : board.cellAt(i, other)).value,
    );
    if (otherValues.any((v) => v == null)) continue;

    var identical = true;
    for (int i = 0; i < n; i++) {
      if (values[i] != otherValues[i]) {
        identical = false;
        break;
      }
    }
    if (identical) {
      return LineViolation(
        isRow:      isRow,
        index:      index,
        kind:       ViolationKind.duplicate,
        otherIndex: other,
      );
    }
  }

  return null;
}
