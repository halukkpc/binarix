import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/features/achievements/domain/entities/achievement.dart';

/// Başarımın tam (lokalize) başlığını döndürür.
String achievementTitle(AppLocalizations l10n, Achievement achievement) =>
    _resolveKey(l10n, achievement.titleKey);

/// Başarımın tam (lokalize) açıklamasını döndürür.
String achievementDesc(AppLocalizations l10n, Achievement achievement) =>
    _resolveKey(l10n, achievement.descKey);

/// Kategoriye göre sembol — yalnızca [achievementIcon] bir id için tanım
/// bulamazsa (örn. henüz tanımlanmamış yeni bir başarım) yedek olarak
/// kullanılır.
IconData achievementCategoryIcon(AchievementCategory category) => switch (category) {
      AchievementCategory.basic      => Icons.grid_on,
      AchievementCategory.perfection => Icons.star_rounded,
      AchievementCategory.speed      => Icons.bolt_rounded,
      AchievementCategory.quantity   => Icons.layers_rounded,
      AchievementCategory.binaryPlus => Icons.add_circle_outline,
      AchievementCategory.secret     => Icons.help_outline_rounded,
    };

/// Her başarıma özgü ikon — id bazlı, kategori bazlı tekrarın önüne geçer.
IconData achievementIcon(int id) => switch (id) {
      // ── Temel ─────────────────────────────────────────────
      1  => Icons.flag_rounded,             // İlk Bit
      2  => Icons.grid_view_rounded,        // Sıfır ve Bir (6×6)
      3  => Icons.grid_on_rounded,          // Izgara Ustası (8×8)
      4  => Icons.apps_rounded,             // Sekizli Simetri (10×10)
      5  => Icons.dashboard_rounded,        // On Kere On (12×12)
      8  => Icons.all_inclusive_rounded,    // Tüm Boyutlar
      9  => Icons.local_fire_department_rounded, // Zorluk Avcısı
      10 => Icons.alt_route_rounded,        // Binary Yolculuğu
      // ── Mükemmellik ───────────────────────────────────────
      11 => Icons.auto_awesome_rounded,     // Tertemiz
      12 => Icons.psychology_alt_rounded,   // İpuçsuz
      13 => Icons.lightbulb_rounded,        // Saf Mantık
      14 => Icons.whatshot_rounded,         // Mükemmel Seri
      15 => Icons.block_rounded,            // Geri Almadan
      16 => Icons.shield_rounded,           // Çelik Zihin
      17 => Icons.diamond_rounded,          // Kristal Kafes
      18 => Icons.wb_sunny_rounded,         // Gölgesiz
      19 => Icons.loop_rounded,             // Sonsuz Saf
      20 => Icons.military_tech_rounded,    // Efsane
      // ── Hız ───────────────────────────────────────────────
      21 => Icons.bolt_rounded,             // Şimşek Parmaklı
      22 => Icons.air_rounded,              // Fırtına Gibi
      23 => Icons.speed_rounded,            // Rüzgar Hızı
      24 => Icons.hourglass_bottom_rounded, // Kronos
      25 => Icons.timer_rounded,            // Zaman Hırsızı
      26 => Icons.directions_run_rounded,   // Dur Durak Bilmez
      27 => Icons.emoji_events_rounded,     // Günün Rekoru
      28 => Icons.av_timer_rounded,         // Saniye Avcısı
      29 => Icons.rocket_launch_rounded,    // Turbo Bit
      30 => Icons.flash_on_rounded,         // Işık Hızı
      // ── Miktar ────────────────────────────────────────────
      31 => Icons.repeat_rounded,           // İlk Onluk
      32 => Icons.repeat_one_rounded,       // Elli Kez
      33 => Icons.percent_rounded,          // Yüzlük
      34 => Icons.workspace_premium_rounded,// Beş Yüz Bit
      35 => Icons.stars_rounded,            // Binarix Efendisi
      36 => Icons.collections_bookmark_rounded, // Zorluk Koleksiyoncusu
      37 => Icons.calendar_view_week_rounded,   // Haftanın Oyuncusu
      38 => Icons.calendar_month_rounded,   // Ay Boyunca
      39 => Icons.eco_rounded,              // Mevsimlik
      40 => Icons.event_repeat_rounded,     // Günlük Ritim
      // ── Binary+ ───────────────────────────────────────────
      41 => Icons.add_circle_rounded,       // Artı Keşfi
      42 => Icons.compare_arrows_rounded,   // Eşit mi Farklı mı
      43 => Icons.tag_rounded,              // Sembol Ustası
      44 => Icons.link_rounded,             // Zincir Çözen
      45 => Icons.rule_rounded,             // Kısıtlar Üstü
      46 => Icons.functions_rounded,        // × ve =
      47 => Icons.psychology_rounded,       // Sembolik Düşünür
      48 => Icons.add_box_rounded,          // Artı Şampiyonu
      49 => Icons.gpp_maybe_rounded,        // Kural Tanımaz
      50 => Icons.inventory_2_rounded,      // Tam Paket
      // ── Gizli ─────────────────────────────────────────────
      51 => Icons.nightlight_round,         // Gece Kuşu
      52 => Icons.wb_twilight_rounded,      // Sabahçı
      53 => Icons.brightness_high_rounded,  // Işıklarım Sönmedi
      54 => Icons.favorite_rounded,         // Vazgeçmedim
      55 => Icons.celebration_rounded,      // Yılbaşı Bulmacası
      56 => Icons.cake_rounded,             // Doğum Günü Biti
      57 => Icons.fast_forward_rounded,     // Hızlı Terk
      58 => Icons.event_available_rounded,  // Mükemmel Hafta
      59 => Icons.sync_rounded,             // Sonsuz Döngü
      60 => Icons.auto_awesome_motion_rounded, // Logiko Ruhu
      61 => Icons.verified_rounded,         // Adanmış Çözücü (30 gün günlük bulmaca streak'i)
      _  => Icons.emoji_events_rounded,
    };

/// "Altın açı" (~137.5°) ile ardışık id'ler arasında her zaman belirgin
/// ton farkı garanti eden pastel renk — cırtlak/canlı renklerden kaçınmak
/// için doygunluk ve parlaklık aralığı sıkı tutulur (bkz. seviye çubuğu
/// renklendirmesinde kullanılan aynı teknik, [DailyPuzzleCard.levelColor]).
const double _goldenAngle = 137.50776;

Color achievementColor(int id, {required bool isDark}) {
  final hue = (id * _goldenAngle) % 360.0;
  return HSLColor.fromAHSL(
    1.0,
    hue,
    0.45,
    isDark ? 0.32 : 0.82,
  ).toColor();
}

String _resolveKey(AppLocalizations l10n, String key) {
  // Generated l10n sınıfından reflection olmadan key → değer eşleme.
  // ARB dosyasındaki her anahtar için getter üretilir; map tablosu kullanıyoruz.
  final map = _buildMap(l10n);
  return map[key] ?? key;
}

Map<String, String> _buildMap(AppLocalizations l10n) => {
      'achievement_1_title':  l10n.achievement_1_title,
      'achievement_1_desc':   l10n.achievement_1_desc,
      'achievement_2_title':  l10n.achievement_2_title,
      'achievement_2_desc':   l10n.achievement_2_desc,
      'achievement_3_title':  l10n.achievement_3_title,
      'achievement_3_desc':   l10n.achievement_3_desc,
      'achievement_4_title':  l10n.achievement_4_title,
      'achievement_4_desc':   l10n.achievement_4_desc,
      'achievement_5_title':  l10n.achievement_5_title,
      'achievement_5_desc':   l10n.achievement_5_desc,
      'achievement_8_title':  l10n.achievement_8_title,
      'achievement_8_desc':   l10n.achievement_8_desc,
      'achievement_9_title':  l10n.achievement_9_title,
      'achievement_9_desc':   l10n.achievement_9_desc,
      'achievement_10_title': l10n.achievement_10_title,
      'achievement_10_desc':  l10n.achievement_10_desc,
      'achievement_11_title': l10n.achievement_11_title,
      'achievement_11_desc':  l10n.achievement_11_desc,
      'achievement_12_title': l10n.achievement_12_title,
      'achievement_12_desc':  l10n.achievement_12_desc,
      'achievement_13_title': l10n.achievement_13_title,
      'achievement_13_desc':  l10n.achievement_13_desc,
      'achievement_14_title': l10n.achievement_14_title,
      'achievement_14_desc':  l10n.achievement_14_desc,
      'achievement_15_title': l10n.achievement_15_title,
      'achievement_15_desc':  l10n.achievement_15_desc,
      'achievement_16_title': l10n.achievement_16_title,
      'achievement_16_desc':  l10n.achievement_16_desc,
      'achievement_17_title': l10n.achievement_17_title,
      'achievement_17_desc':  l10n.achievement_17_desc,
      'achievement_18_title': l10n.achievement_18_title,
      'achievement_18_desc':  l10n.achievement_18_desc,
      'achievement_19_title': l10n.achievement_19_title,
      'achievement_19_desc':  l10n.achievement_19_desc,
      'achievement_20_title': l10n.achievement_20_title,
      'achievement_20_desc':  l10n.achievement_20_desc,
      'achievement_21_title': l10n.achievement_21_title,
      'achievement_21_desc':  l10n.achievement_21_desc,
      'achievement_22_title': l10n.achievement_22_title,
      'achievement_22_desc':  l10n.achievement_22_desc,
      'achievement_23_title': l10n.achievement_23_title,
      'achievement_23_desc':  l10n.achievement_23_desc,
      'achievement_24_title': l10n.achievement_24_title,
      'achievement_24_desc':  l10n.achievement_24_desc,
      'achievement_25_title': l10n.achievement_25_title,
      'achievement_25_desc':  l10n.achievement_25_desc,
      'achievement_26_title': l10n.achievement_26_title,
      'achievement_26_desc':  l10n.achievement_26_desc,
      'achievement_27_title': l10n.achievement_27_title,
      'achievement_27_desc':  l10n.achievement_27_desc,
      'achievement_28_title': l10n.achievement_28_title,
      'achievement_28_desc':  l10n.achievement_28_desc,
      'achievement_29_title': l10n.achievement_29_title,
      'achievement_29_desc':  l10n.achievement_29_desc,
      'achievement_30_title': l10n.achievement_30_title,
      'achievement_30_desc':  l10n.achievement_30_desc,
      'achievement_31_title': l10n.achievement_31_title,
      'achievement_31_desc':  l10n.achievement_31_desc,
      'achievement_32_title': l10n.achievement_32_title,
      'achievement_32_desc':  l10n.achievement_32_desc,
      'achievement_33_title': l10n.achievement_33_title,
      'achievement_33_desc':  l10n.achievement_33_desc,
      'achievement_34_title': l10n.achievement_34_title,
      'achievement_34_desc':  l10n.achievement_34_desc,
      'achievement_35_title': l10n.achievement_35_title,
      'achievement_35_desc':  l10n.achievement_35_desc,
      'achievement_36_title': l10n.achievement_36_title,
      'achievement_36_desc':  l10n.achievement_36_desc,
      'achievement_37_title': l10n.achievement_37_title,
      'achievement_37_desc':  l10n.achievement_37_desc,
      'achievement_38_title': l10n.achievement_38_title,
      'achievement_38_desc':  l10n.achievement_38_desc,
      'achievement_39_title': l10n.achievement_39_title,
      'achievement_39_desc':  l10n.achievement_39_desc,
      'achievement_40_title': l10n.achievement_40_title,
      'achievement_40_desc':  l10n.achievement_40_desc,
      'achievement_41_title': l10n.achievement_41_title,
      'achievement_41_desc':  l10n.achievement_41_desc,
      'achievement_42_title': l10n.achievement_42_title,
      'achievement_42_desc':  l10n.achievement_42_desc,
      'achievement_43_title': l10n.achievement_43_title,
      'achievement_43_desc':  l10n.achievement_43_desc,
      'achievement_44_title': l10n.achievement_44_title,
      'achievement_44_desc':  l10n.achievement_44_desc,
      'achievement_45_title': l10n.achievement_45_title,
      'achievement_45_desc':  l10n.achievement_45_desc,
      'achievement_46_title': l10n.achievement_46_title,
      'achievement_46_desc':  l10n.achievement_46_desc,
      'achievement_47_title': l10n.achievement_47_title,
      'achievement_47_desc':  l10n.achievement_47_desc,
      'achievement_48_title': l10n.achievement_48_title,
      'achievement_48_desc':  l10n.achievement_48_desc,
      'achievement_49_title': l10n.achievement_49_title,
      'achievement_49_desc':  l10n.achievement_49_desc,
      'achievement_50_title': l10n.achievement_50_title,
      'achievement_50_desc':  l10n.achievement_50_desc,
      'achievement_51_title': l10n.achievement_51_title,
      'achievement_51_desc':  l10n.achievement_51_desc,
      'achievement_52_title': l10n.achievement_52_title,
      'achievement_52_desc':  l10n.achievement_52_desc,
      'achievement_53_title': l10n.achievement_53_title,
      'achievement_53_desc':  l10n.achievement_53_desc,
      'achievement_54_title': l10n.achievement_54_title,
      'achievement_54_desc':  l10n.achievement_54_desc,
      'achievement_55_title': l10n.achievement_55_title,
      'achievement_55_desc':  l10n.achievement_55_desc,
      'achievement_56_title': l10n.achievement_56_title,
      'achievement_56_desc':  l10n.achievement_56_desc,
      'achievement_57_title': l10n.achievement_57_title,
      'achievement_57_desc':  l10n.achievement_57_desc,
      'achievement_58_title': l10n.achievement_58_title,
      'achievement_58_desc':  l10n.achievement_58_desc,
      'achievement_59_title': l10n.achievement_59_title,
      'achievement_59_desc':  l10n.achievement_59_desc,
      'achievement_60_title': l10n.achievement_60_title,
      'achievement_60_desc':  l10n.achievement_60_desc,
      'achievement_61_title': l10n.achievement_61_title,
      'achievement_61_desc':  l10n.achievement_61_desc,
    };
