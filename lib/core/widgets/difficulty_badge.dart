import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/core/extensions/difficulty_extensions.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';

class DifficultyBadge extends StatelessWidget {
  final TakuzuDifficulty difficulty;

  const DifficultyBadge({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final l10n          = AppLocalizations.of(context)!;
    final colorBlindMode = context.select((SettingsCubit c) => c.state.colorBlindMode);
    final color = _color(colorBlindMode);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color:        color.withAlpha(30),
        borderRadius: Spacing.brPill,
        border:       Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (colorBlindMode) ...[
            Text(
              _prefix,
              style: TextStyle(
                color:      color,
                fontWeight: FontWeight.w800,
                fontSize:   12,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            difficulty.localizedLabel(l10n),
            style: TextStyle(
              color:      color,
              fontWeight: FontWeight.w600,
              fontSize:   12,
            ),
          ),
        ],
      ),
    );
  }

  Color _color(bool colorBlindMode) => colorBlindMode
      ? switch (difficulty) {
          TakuzuDifficulty.easy   => ColorTokens.difficultyEasyColorBlind,
          TakuzuDifficulty.medium => ColorTokens.difficultyMediumColorBlind,
          TakuzuDifficulty.hard   => ColorTokens.difficultyHardColorBlind,
          TakuzuDifficulty.expert => ColorTokens.difficultyExpertColorBlind,
        }
      : switch (difficulty) {
          TakuzuDifficulty.easy   => ColorTokens.difficultyEasy,
          TakuzuDifficulty.medium => ColorTokens.difficultyMedium,
          TakuzuDifficulty.hard   => ColorTokens.difficultyHard,
          TakuzuDifficulty.expert => ColorTokens.difficultyExpert,
        };

  String get _prefix => switch (difficulty) {
    TakuzuDifficulty.easy   => '①',
    TakuzuDifficulty.medium => '②',
    TakuzuDifficulty.hard   => '③',
    TakuzuDifficulty.expert => '④',
  };
}
