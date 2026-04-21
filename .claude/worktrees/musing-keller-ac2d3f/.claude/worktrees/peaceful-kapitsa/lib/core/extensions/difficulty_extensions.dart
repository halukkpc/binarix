import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';

extension DifficultyExtensions on TakuzuDifficulty {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case TakuzuDifficulty.easy:
        return 'Başlangıç';
      case TakuzuDifficulty.medium:
        return 'Orta';
      case TakuzuDifficulty.hard:
        return 'Zor';
      case TakuzuDifficulty.expert:
        return 'Uzman';
    }
  }
}