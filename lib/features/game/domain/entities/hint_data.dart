import 'package:equatable/equatable.dart';

/// İpucu mekanizmasının ürettiği tavsiye verisi — hangi hücreye hangi
/// değerin yazılacağı dışında bir bilgi taşımaz; oyuncuya kural/strateji
/// mesajı gösterilmez, sadece görsel bir parlama efektiyle fark ettirilir.
class HintData extends Equatable {
  final int row;
  final int col;
  final int value;

  const HintData({
    required this.row,
    required this.col,
    required this.value,
  });

  @override
  List<Object?> get props => [row, col, value];
}
