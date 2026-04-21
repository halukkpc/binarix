import 'package:flutter/material.dart';

/// Geçen süreyi `mm:ss` formatında gösteren widget.
class TimerWidget extends StatelessWidget {
  final Duration elapsed;

  const TimerWidget({super.key, required this.elapsed});

  @override
  Widget build(BuildContext context) {
    final minutes = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');

    return Semantics(
      label: 'Süre: $minutes dakika $seconds saniye',
      child: Text(
        '$minutes:$seconds',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              letterSpacing: 2,
            ),
      ),
    );
  }
}
