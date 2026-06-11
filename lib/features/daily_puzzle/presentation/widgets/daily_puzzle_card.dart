import 'package:flutter/material.dart';

import 'package:binarix/generated/l10n/app_localizations.dart';

/// Ana ekrandaki Günlük Bulmaca durum kartı.
class DailyPuzzleCard extends StatelessWidget {
  final int          streakCount;
  final bool         todayCompleted;
  final VoidCallback onPlay;
  final VoidCallback onOpenWithId;

  const DailyPuzzleCard({
    super.key,
    required this.streakCount,
    required this.todayCompleted,
    required this.onPlay,
    required this.onOpenWithId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final button = GestureDetector(
      onTap: onPlay,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFE8A855),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft:     Radius.circular(16),
                  bottomLeft:  Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(
                    '$streakCount ${l10n.dailyPuzzleDayUnit}',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A)),
                  ),
                ],
              ),
            ),
            Container(width: 1, height: 50, color: Colors.black12),
            Expanded(
              child: Center(
                child: Text(
                  todayCompleted ? l10n.infoPanelOk : l10n.dailyPuzzle,
                  style: const TextStyle(
                    fontSize:   15,
                    fontWeight: FontWeight.w500,
                    color:      Color(0xFF1A1A1A),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return todayCompleted ? Opacity(opacity: 0.75, child: button) : button;
  }
}
