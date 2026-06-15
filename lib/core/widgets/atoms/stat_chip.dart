import 'package:flutter/material.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// [StatChip] üzerinde gösterilen sayaç türü.
enum StatChipType { heart, coin }

/// Kalp / coin gibi sayaçlar için ikon + değer çipi.
class StatChip extends StatelessWidget {
  final StatChipType type;
  final int value;

  const StatChip({super.key, required this.type, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (icon, iconColor) = switch (type) {
      StatChipType.heart => (Icons.favorite_rounded, ColorTokens.error),
      StatChipType.coin => (Icons.monetization_on_rounded, ColorTokens.coinColor),
    };

    final bg = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final fg = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.xs),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: Spacing.brPill,
        boxShadow: Spacing.chipShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: Spacing.xs),
          Text('$value', style: AppTextStyles.labelLarge.copyWith(color: fg)),
        ],
      ),
    );
  }
}
