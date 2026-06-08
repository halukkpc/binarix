import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';

extension DifficultyExtensions on TakuzuDifficulty {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case TakuzuDifficulty.easy:   return l10n.easy;
      case TakuzuDifficulty.medium: return l10n.medium;
      case TakuzuDifficulty.hard:   return l10n.hard;
      case TakuzuDifficulty.expert: return l10n.expert;
    }
  }

  String localizedAbbr(AppLocalizations l10n) {
    switch (this) {
      case TakuzuDifficulty.easy:   return l10n.easyAbbr;
      case TakuzuDifficulty.medium: return l10n.mediumAbbr;
      case TakuzuDifficulty.hard:   return l10n.hardAbbr;
      case TakuzuDifficulty.expert: return l10n.expertAbbr;
    }
  }
}