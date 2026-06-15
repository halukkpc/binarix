import 'package:flutter/material.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// Tam yuvarlak (pill) rozet — örn. "DAILY CHALLENGE" etiketi.
///
/// Renk verilmezse accent tonlarından (soft arka plan + koyu metin)
/// türetilir.
class PillBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final IconData? icon;

  const PillBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ?? (isDark ? ColorTokens.accentLightDk : ColorTokens.accentLight);
    final fg = foregroundColor ?? (isDark ? ColorTokens.accentDk : ColorTokens.accentDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.xs),
      decoration: BoxDecoration(color: bg, borderRadius: Spacing.brPill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: Spacing.xs),
          ],
          Text(label.toUpperCase(), style: AppTextStyles.eyebrow.copyWith(color: fg)),
        ],
      ),
    );
  }
}
