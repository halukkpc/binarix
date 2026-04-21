import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/app/theme/app_colors.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/core/extensions/difficulty_extensions.dart';

class DifficultyBadge extends StatelessWidget {
  final TakuzuDifficulty difficulty;

  const DifficultyBadge({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color:        _color.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: _color, width: 1),
      ),
      child: Text(
        difficulty.localizedLabel(l10n),
        style: TextStyle(
          color:      _color,
          fontWeight: FontWeight.w600,
          fontSize:   12,
        ),
      ),
    );
  }

  Color get _color => switch (difficulty) {
        TakuzuDifficulty.easy   => AppColors.difficultyEasy,
        TakuzuDifficulty.medium => AppColors.difficultyMedium,
        TakuzuDifficulty.hard   => AppColors.difficultyHard,
        TakuzuDifficulty.expert => AppColors.difficultyExpert,
      };
}
