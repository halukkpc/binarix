import 'package:equatable/equatable.dart';

/// Bir satır/sütunda tespit edilen kural ihlalinin türü.
enum ViolationKind {
  /// Yan yana (veya alt alta) 3 aynı değer.
  consecutive,

  /// 0 ve 1 sayısı eşit değil.
  imbalance,

  /// Başka bir tam dolu satır/sütun ile birebir aynı.
  duplicate,
}

/// "Hataları Göster" taramasının ürettiği tek bir satır/sütun ihlali.
class LineViolation extends Equatable {
  final bool          isRow;
  final int           index;
  final ViolationKind kind;

  /// [ViolationKind.consecutive] için tekrar eden değer (0 veya 1).
  final int? value;

  /// [ViolationKind.duplicate] için aynı olan diğer satır/sütun indeksi.
  final int? otherIndex;

  const LineViolation({
    required this.isRow,
    required this.index,
    required this.kind,
    this.value,
    this.otherIndex,
  });

  @override
  List<Object?> get props => [isRow, index, kind, value, otherIndex];
}
