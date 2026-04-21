import 'package:equatable/equatable.dart';

/// Takuzu tahtasındaki tek bir hücre.
///
/// [value]: `0`, `1` veya `null` (boş).
/// [isGiven]: başlangıçta verilmiş, değiştirilemez mi?
/// [hasViolation]: kural ihlali varsa `true`.
class Cell extends Equatable {
  final int?  value;
  final bool  isGiven;
  final bool  hasViolation;

  const Cell({
    this.value,
    this.isGiven      = false,
    this.hasViolation = false,
  });

  bool get isEmpty  => value == null;
  bool get isOne    => value == 1;
  bool get isZero   => value == 0;

  Cell copyWith({
    int?  value,
    bool? isGiven,
    bool? hasViolation,
    bool  clearValue = false,
  }) =>
      Cell(
        value:        clearValue ? null : (value ?? this.value),
        isGiven:      isGiven      ?? this.isGiven,
        hasViolation: hasViolation ?? this.hasViolation,
      );

  @override
  List<Object?> get props => [value, isGiven, hasViolation];
}
