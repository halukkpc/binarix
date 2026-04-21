import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/features/achievements/domain/entities/achievement.dart';

/// 60 başarımın statik tanım listesi.
/// Kilit durumu (isUnlocked) burada tutulmaz — AchievementCubit yönetir.
abstract final class AchievementDefinitions {
  static const List<Achievement> all = [
    // ── Temel ─────────────────────────────────────────────
    Achievement(id: 1,  titleKey: 'achievement_1_title',  descKey: 'achievement_1_desc',  category: AchievementCategory.basic),
    Achievement(id: 2,  titleKey: 'achievement_2_title',  descKey: 'achievement_2_desc',  category: AchievementCategory.basic),
    Achievement(id: 3,  titleKey: 'achievement_3_title',  descKey: 'achievement_3_desc',  category: AchievementCategory.basic),
    Achievement(id: 4,  titleKey: 'achievement_4_title',  descKey: 'achievement_4_desc',  category: AchievementCategory.basic),
    Achievement(id: 5,  titleKey: 'achievement_5_title',  descKey: 'achievement_5_desc',  category: AchievementCategory.basic),
    Achievement(id: 6,  titleKey: 'achievement_6_title',  descKey: 'achievement_6_desc',  category: AchievementCategory.basic),
    Achievement(id: 7,  titleKey: 'achievement_7_title',  descKey: 'achievement_7_desc',  category: AchievementCategory.basic),
    Achievement(id: 8,  titleKey: 'achievement_8_title',  descKey: 'achievement_8_desc',  category: AchievementCategory.basic),
    Achievement(id: 9,  titleKey: 'achievement_9_title',  descKey: 'achievement_9_desc',  category: AchievementCategory.basic),
    Achievement(id: 10, titleKey: 'achievement_10_title', descKey: 'achievement_10_desc', category: AchievementCategory.basic),
    // ── Mükemmellik ───────────────────────────────────────
    Achievement(id: 11, titleKey: 'achievement_11_title', descKey: 'achievement_11_desc', category: AchievementCategory.perfection),
    Achievement(id: 12, titleKey: 'achievement_12_title', descKey: 'achievement_12_desc', category: AchievementCategory.perfection),
    Achievement(id: 13, titleKey: 'achievement_13_title', descKey: 'achievement_13_desc', category: AchievementCategory.perfection),
    Achievement(id: 14, titleKey: 'achievement_14_title', descKey: 'achievement_14_desc', category: AchievementCategory.perfection),
    Achievement(id: 15, titleKey: 'achievement_15_title', descKey: 'achievement_15_desc', category: AchievementCategory.perfection),
    Achievement(id: 16, titleKey: 'achievement_16_title', descKey: 'achievement_16_desc', category: AchievementCategory.perfection),
    Achievement(id: 17, titleKey: 'achievement_17_title', descKey: 'achievement_17_desc', category: AchievementCategory.perfection),
    Achievement(id: 18, titleKey: 'achievement_18_title', descKey: 'achievement_18_desc', category: AchievementCategory.perfection),
    Achievement(id: 19, titleKey: 'achievement_19_title', descKey: 'achievement_19_desc', category: AchievementCategory.perfection),
    Achievement(id: 20, titleKey: 'achievement_20_title', descKey: 'achievement_20_desc', category: AchievementCategory.perfection),
    // ── Hız ───────────────────────────────────────────────
    Achievement(id: 21, titleKey: 'achievement_21_title', descKey: 'achievement_21_desc', category: AchievementCategory.speed),
    Achievement(id: 22, titleKey: 'achievement_22_title', descKey: 'achievement_22_desc', category: AchievementCategory.speed),
    Achievement(id: 23, titleKey: 'achievement_23_title', descKey: 'achievement_23_desc', category: AchievementCategory.speed),
    Achievement(id: 24, titleKey: 'achievement_24_title', descKey: 'achievement_24_desc', category: AchievementCategory.speed),
    Achievement(id: 25, titleKey: 'achievement_25_title', descKey: 'achievement_25_desc', category: AchievementCategory.speed),
    Achievement(id: 26, titleKey: 'achievement_26_title', descKey: 'achievement_26_desc', category: AchievementCategory.speed),
    Achievement(id: 27, titleKey: 'achievement_27_title', descKey: 'achievement_27_desc', category: AchievementCategory.speed),
    Achievement(id: 28, titleKey: 'achievement_28_title', descKey: 'achievement_28_desc', category: AchievementCategory.speed),
    Achievement(id: 29, titleKey: 'achievement_29_title', descKey: 'achievement_29_desc', category: AchievementCategory.speed),
    Achievement(id: 30, titleKey: 'achievement_30_title', descKey: 'achievement_30_desc', category: AchievementCategory.speed),
    // ── Miktar ────────────────────────────────────────────
    Achievement(id: 31, titleKey: 'achievement_31_title', descKey: 'achievement_31_desc', category: AchievementCategory.quantity),
    Achievement(id: 32, titleKey: 'achievement_32_title', descKey: 'achievement_32_desc', category: AchievementCategory.quantity),
    Achievement(id: 33, titleKey: 'achievement_33_title', descKey: 'achievement_33_desc', category: AchievementCategory.quantity),
    Achievement(id: 34, titleKey: 'achievement_34_title', descKey: 'achievement_34_desc', category: AchievementCategory.quantity),
    Achievement(id: 35, titleKey: 'achievement_35_title', descKey: 'achievement_35_desc', category: AchievementCategory.quantity),
    Achievement(id: 36, titleKey: 'achievement_36_title', descKey: 'achievement_36_desc', category: AchievementCategory.quantity),
    Achievement(id: 37, titleKey: 'achievement_37_title', descKey: 'achievement_37_desc', category: AchievementCategory.quantity),
    Achievement(id: 38, titleKey: 'achievement_38_title', descKey: 'achievement_38_desc', category: AchievementCategory.quantity),
    Achievement(id: 39, titleKey: 'achievement_39_title', descKey: 'achievement_39_desc', category: AchievementCategory.quantity),
    Achievement(id: 40, titleKey: 'achievement_40_title', descKey: 'achievement_40_desc', category: AchievementCategory.quantity),
    // ── Binary+ ───────────────────────────────────────────
    Achievement(id: 41, titleKey: 'achievement_41_title', descKey: 'achievement_41_desc', category: AchievementCategory.binaryPlus),
    Achievement(id: 42, titleKey: 'achievement_42_title', descKey: 'achievement_42_desc', category: AchievementCategory.binaryPlus),
    Achievement(id: 43, titleKey: 'achievement_43_title', descKey: 'achievement_43_desc', category: AchievementCategory.binaryPlus),
    Achievement(id: 44, titleKey: 'achievement_44_title', descKey: 'achievement_44_desc', category: AchievementCategory.binaryPlus),
    Achievement(id: 45, titleKey: 'achievement_45_title', descKey: 'achievement_45_desc', category: AchievementCategory.binaryPlus),
    Achievement(id: 46, titleKey: 'achievement_46_title', descKey: 'achievement_46_desc', category: AchievementCategory.binaryPlus),
    Achievement(id: 47, titleKey: 'achievement_47_title', descKey: 'achievement_47_desc', category: AchievementCategory.binaryPlus),
    Achievement(id: 48, titleKey: 'achievement_48_title', descKey: 'achievement_48_desc', category: AchievementCategory.binaryPlus),
    Achievement(id: 49, titleKey: 'achievement_49_title', descKey: 'achievement_49_desc', category: AchievementCategory.binaryPlus),
    Achievement(id: 50, titleKey: 'achievement_50_title', descKey: 'achievement_50_desc', category: AchievementCategory.binaryPlus),
    // ── Gizli ─────────────────────────────────────────────
    Achievement(id: 51, titleKey: 'achievement_51_title', descKey: 'achievement_51_desc', category: AchievementCategory.secret),
    Achievement(id: 52, titleKey: 'achievement_52_title', descKey: 'achievement_52_desc', category: AchievementCategory.secret),
    Achievement(id: 53, titleKey: 'achievement_53_title', descKey: 'achievement_53_desc', category: AchievementCategory.secret),
    Achievement(id: 54, titleKey: 'achievement_54_title', descKey: 'achievement_54_desc', category: AchievementCategory.secret),
    Achievement(id: 55, titleKey: 'achievement_55_title', descKey: 'achievement_55_desc', category: AchievementCategory.secret),
    Achievement(id: 56, titleKey: 'achievement_56_title', descKey: 'achievement_56_desc', category: AchievementCategory.secret),
    Achievement(id: 57, titleKey: 'achievement_57_title', descKey: 'achievement_57_desc', category: AchievementCategory.secret),
    Achievement(id: 58, titleKey: 'achievement_58_title', descKey: 'achievement_58_desc', category: AchievementCategory.secret),
    Achievement(id: 59, titleKey: 'achievement_59_title', descKey: 'achievement_59_desc', category: AchievementCategory.secret),
    Achievement(id: 60, titleKey: 'achievement_60_title', descKey: 'achievement_60_desc', category: AchievementCategory.secret),
  ];
}
