import 'package:flutter/material.dart';

import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

/// Geçen süreyi `mm:ss` formatında mono yazıyla gösterir.
class TimerWidget extends StatelessWidget {
  final Duration elapsed;
  final double fontSize;

  const TimerWidget({super.key, required this.elapsed, this.fontSize = 16});

  @override
  Widget build(BuildContext context) {
    final p       = PaperPalette.of(context);
    final l10n    = AppLocalizations.of(context)!;
    final hours   = elapsed.inHours;
    final minutes = (hours > 0 ? elapsed.inMinutes.remainder(60) : elapsed.inMinutes)
        .toString()
        .padLeft(2, '0');
    final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    final text    = hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';

    return Semantics(
      label: l10n.timerSemanticLabel(minutes, seconds),
      child: Text(
        text,
        style: PaperText.monoStyle(p.ink, size: fontSize, weight: FontWeight.w700).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
