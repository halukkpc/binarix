import 'package:binarix/core/constants/enums.dart';

/// Tek bir başarımı temsil eden veri sınıfı.
class Achievement {
  final int                 id;
  final String              titleKey;
  final String              descKey;
  final AchievementCategory category;
  final bool                isUnlocked;

  const Achievement({
    required this.id,
    required this.titleKey,
    required this.descKey,
    required this.category,
    this.isUnlocked = false,
  });

  Achievement copyWith({bool? isUnlocked}) => Achievement(
        id:         id,
        titleKey:   titleKey,
        descKey:    descKey,
        category:   category,
        isUnlocked: isUnlocked ?? this.isUnlocked,
      );
}
