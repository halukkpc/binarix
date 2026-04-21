import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/cell.dart';

/// Board'un JSON serileştirme/deserileştirme katmanı.
///
/// Domain entity'si [Board]'u SQLite / SharedPreferences
/// için düz veri yapısına dönüştürür.
class BoardModel {
  final int         size;
  final List<int?>  values;   // row-major düz liste; null = boş
  final List<bool>  givens;   // hangi hücreler başlangıç verisi

  const BoardModel({
    required this.size,
    required this.values,
    required this.givens,
  });

  // ── Domain → Model ─────────────────────────────────────
  factory BoardModel.fromEntity(Board board) {
    final values = <int?>[];
    final givens = <bool>[];
    for (int r = 0; r < board.size; r++) {
      for (int c = 0; c < board.size; c++) {
        final cell = board.cellAt(r, c);
        values.add(cell.value);
        givens.add(cell.isGiven);
      }
    }
    return BoardModel(size: board.size, values: values, givens: givens);
  }

  // ── Model → Domain ─────────────────────────────────────
  Board toEntity() {
    final cells = List.generate(
      size,
      (r) => List.generate(
        size,
        (c) {
          final idx = r * size + c;
          return Cell(
            value:   values[idx],
            isGiven: givens[idx],
          );
        },
        growable: false,
      ),
      growable: false,
    );
    return Board(size: size, cells: cells);
  }

  // ── JSON ────────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
        'size':   size,
        'values': values,
        'givens': givens.map((b) => b ? 1 : 0).toList(),
      };

  factory BoardModel.fromJson(Map<String, dynamic> json) {
    final rawValues = List<dynamic>.from(json['values'] as List);
    final rawGivens = List<dynamic>.from(json['givens'] as List);

    return BoardModel(
      size:   json['size'] as int,
      values: rawValues.map((v) => v as int?).toList(),
      givens: rawGivens.map((v) => (v as int) == 1).toList(),
    );
  }
}
