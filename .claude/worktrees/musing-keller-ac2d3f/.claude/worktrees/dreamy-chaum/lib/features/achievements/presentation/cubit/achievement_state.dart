import 'package:binarix/features/achievements/domain/entities/achievement.dart';

class AchievementState {
  final List<Achievement> achievements;
  final List<Achievement> newlyUnlocked; // son oyundan kazanılanlar

  const AchievementState({
    required this.achievements,
    this.newlyUnlocked = const [],
  });

  AchievementState copyWith({
    List<Achievement>? achievements,
    List<Achievement>? newlyUnlocked,
  }) =>
      AchievementState(
        achievements:   achievements   ?? this.achievements,
        newlyUnlocked:  newlyUnlocked  ?? this.newlyUnlocked,
      );

  int get unlockedCount => achievements.where((a) => a.isUnlocked).length;
}
