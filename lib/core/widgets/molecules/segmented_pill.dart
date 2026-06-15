import 'package:flutter/material.dart';

import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// Pill şeklinde segmented control — örn. ızgara boyutu / zorluk seçimi.
///
/// Seçili seçenek beyaz (yüzey) bir pill ile vurgulanır, geri kalanı
/// şeffaf kalır.
class SegmentedPill<T> extends StatelessWidget {
  final List<T> options;
  final T value;
  final ValueChanged<T> onChanged;
  final String Function(T) labelBuilder;

  const SegmentedPill({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    required this.labelBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor    = isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken;
    final thumbColor    = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final selectedFg    = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final unselectedFg  = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.all(Spacing.xs),
      decoration: BoxDecoration(color: trackColor, borderRadius: Spacing.brPill),
      child: Row(
        children: options.map((opt) {
          final selected = opt == value;
          return Expanded(
            child: GestureDetector(
              onTap: selected
                  ? null
                  : () {
                      HapticService.instance.selectionClick();
                      onChanged(opt);
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
                decoration: BoxDecoration(
                  color: selected ? thumbColor : Colors.transparent,
                  borderRadius: Spacing.brPill,
                  boxShadow: selected ? Spacing.chipShadow : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  labelBuilder(opt),
                  style: AppTextStyles.labelLarge.copyWith(
                    color: selected ? selectedFg : unselectedFg,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
