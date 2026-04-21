import 'package:equatable/equatable.dart';

/// PDF rehberindeki strateji seviyesi.
enum HintLevel {
  /// Tahtada yanlış yerleştirilmiş hücre var.
  error,

  /// L1a — Ardışıklık Kısıtlaması: 'X X _' veya '_ X X'.
  consecutive,

  /// L1b — Ardışıklık Kısıtlaması (Ara Boşluk): 'X _ X'.
  gap,

  /// L2 — Parite Dengesi: kota doldu, kalan boşluklar zıt değer.
  quota,

  /// L3 — Benzersizlik Eliminasyonu: son boş hücreyi benzersizlik belirliyor.
  uniqueness,

  /// L4 — Sabit Değer Tespiti: tüm olası tamamlamalarda aynı değer.
  constant,

  /// L5 — Zincirleme Reaksiyon / Çıkmaz Sokak Analizi:
  /// Deneme değeri kural ihlaline yol açıyorsa zıt değer zorunludur.
  chainReaction,

  /// L6 — Geri dönüş: çözüme bakılarak belirlendi.
  fallback,
}

/// İpucu mekanizmasının ürettiği tavsiye verisi.
class HintData extends Equatable {
  final int       row;
  final int       col;

  /// Yerleştirilecek değer. Hata ipuçlarında `null` — değer yerleştirilmez.
  final int?      value;

  /// Aşama 2'de gösterilecek strateji mesajı.
  final String    message;

  /// Hangi stratejiyle tespit edildi.
  final HintLevel level;

  /// Parlama efekti uygulanacak satır indeksleri.
  final List<int> highlightRows;

  /// Parlama efekti uygulanacak sütun indeksleri.
  final List<int> highlightCols;

  /// Parlama efekti uygulanacak belirli hücreler: her eleman `row * 100 + col`.
  final List<int> highlightCells;

  const HintData({
    required this.row,
    required this.col,
    required this.message,
    this.value,
    this.level          = HintLevel.fallback,
    this.highlightRows  = const [],
    this.highlightCols  = const [],
    this.highlightCells = const [],
  });

  bool get isError => level == HintLevel.error;

  @override
  List<Object?> get props => [row, col, value, message, level];
}
