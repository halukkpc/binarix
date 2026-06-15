import 'package:flutter/material.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// [NumberCell] üzerinde gösterilen değer.
enum NumberCellValue { zero, one }

/// Marka motifi — periwinkle "0" / peach "1" karosu, tactile edge ile.
///
/// [PuzzleCell] ile karıştırılmamalı: bu widget dekoratif/önizleme
/// amaçlıdır (örn. ana ekran ikonu, onboarding), oyun ızgarasında
/// kullanılmaz.
class NumberCell extends StatelessWidget {
  final NumberCellValue value;
  final double size;

  const NumberCell({super.key, required this.value, this.size = 56});

  static const double _edgeDepth = 4;

  @override
  Widget build(BuildContext context) {
    final isZero = value == NumberCellValue.zero;
    final surface = isZero ? ColorTokens.tileZero : ColorTokens.tileOne;
    final edge = isZero ? ColorTokens.tileZeroInk : ColorTokens.tileOneInk;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: edge, borderRadius: Spacing.brSm),
      child: Padding(
        padding: const EdgeInsets.only(bottom: _edgeDepth),
        child: DecoratedBox(
          decoration: BoxDecoration(color: surface, borderRadius: Spacing.brSm),
          child: Center(
            child: Text(
              isZero ? '0' : '1',
              style: AppTextStyles.numeral.copyWith(
                fontSize: size * 0.5,
                color: ColorTokens.cellTextOn0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
