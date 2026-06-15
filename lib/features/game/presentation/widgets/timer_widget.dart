import 'package:flutter/material.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

/// Geçen süreyi `mm:ss` formatında gösteren widget.
class TimerWidget extends StatelessWidget {
  final Duration elapsed;

  const TimerWidget({super.key, required this.elapsed});

  @override
  Widget build(BuildContext context) {
    final minutes = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    final l10n    = AppLocalizations.of(context)!;
    final isDark  = Theme.of(context).brightness == Brightness.dark;

    final bgColor   = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final textColor = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;

    return Semantics(
      label: l10n.timerSemanticLabel(minutes, seconds),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.xs),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: Spacing.brPill,
          boxShadow: Spacing.chipShadow,
        ),
        child: Text(
          '$minutes:$seconds',
          style: AppTextStyles.numeral.copyWith(
            fontSize: 28,
            color:    textColor,
          ),
        ),
      ),
    );
  }
}
