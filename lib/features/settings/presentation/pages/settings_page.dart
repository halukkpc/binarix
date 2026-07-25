import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';


import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/background_palette.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/atoms/pill_badge.dart';
import 'package:binarix/core/widgets/molecules/settings_row.dart';
import 'package:binarix/core/widgets/soft_bubble_background.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';

// ── URL sabitleri ─────────────────────────────────────────────────────────────
const _kRateUrl    = 'https://play.google.com/store/apps/details?id=com.logiko.binarix';
const _kPrivacyUrl = 'https://gist.githubusercontent.com/hayalperest44/26e71da671b6d805e9f7ebe570b6f183/raw/0e2e1e91b864ab45678e5b41b4d9b43daddeaf6e/gistfile1.txt';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() => _version = '${info.version} (b${info.buildNumber})');
      }
    });
    context.read<SettingsCubit>().refreshReminderState();
    context.read<SettingsCubit>().refreshBatteryOptimizationState();
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          l10n.settings,
          style: AppTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.w800,
            color: Theme.of(context).brightness == Brightness.dark
                ? ColorTokens.primaryDk
                : ColorTokens.primary,
          ),
        ),
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final cubit  = context.read<SettingsCubit>();
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final primary = isDark ? ColorTokens.primaryDk : ColorTokens.primary;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Spacing.md, Spacing.xs, Spacing.md, Spacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Genel & Oyun ──────────────────────────────────────────
                _SectionHeader(l10n.settingsSectionGeneral),
                _SettingsCard(children: [
                  SettingsRow(
                    icon:      Icons.volume_up_rounded,
                    iconColor: primary,
                    title:     l10n.sound,
                    value:     state.soundEnabled,
                    onChanged: (_) => cubit.toggleSound(),
                  ),
                  const _RowDivider(),
                  SettingsRow(
                    icon:      Icons.vibration_rounded,
                    iconColor: primary,
                    title:     l10n.haptic,
                    value:     state.hapticEnabled,
                    onChanged: (_) => cubit.toggleHaptic(),
                  ),
                  const _RowDivider(),
                  SettingsRow(
                    icon:      Icons.remove_red_eye_outlined,
                    iconColor: primary,
                    title:     l10n.colorBlindMode,
                    value:     state.colorBlindMode,
                    onChanged: (_) => cubit.toggleColorBlindMode(),
                  ),
                  const _RowDivider(),
                  SettingsRow(
                    icon:      Icons.timer_outlined,
                    iconColor: primary,
                    title:     l10n.showTimer,
                    value:     state.showTimer,
                    onChanged: (_) => cubit.toggleShowTimer(),
                  ),
                ]),

                const SizedBox(height: Spacing.lg),

                // ── Bildirimler ───────────────────────────────────────────
                _SectionHeader(l10n.settingsSectionNotifications),
                _SettingsCard(children: [
                  SettingsRow(
                    icon:      Icons.notifications_active_outlined,
                    iconColor: primary,
                    title:     l10n.dailyReminderToggleLabel,
                    value:     state.reminderEnabled,
                    onChanged: (_) => _toggleReminder(context, cubit, state, l10n),
                  ),
                  if (state.reminderEnabled) ...[
                    const _RowDivider(),
                    _NavRow(
                      icon: Icons.schedule_rounded,
                      label: l10n.dailyReminderTimeLabel,
                      trailing: TimeOfDay(
                        hour:   state.reminderHour,
                        minute: state.reminderMinute,
                      ).format(context),
                      onTap: () => _pickReminderTime(context, cubit, state, l10n),
                    ),
                    if (!state.batteryOptimizationIgnored) ...[
                      const _RowDivider(),
                      _BatteryOptimizationNotice(
                        onTap: cubit.requestIgnoreBatteryOptimizations,
                      ),
                    ],
                  ],
                ]),

                const SizedBox(height: Spacing.lg),

                // ── Tema ─────────────────────────────────────────────────
                _SectionHeader(l10n.settingsSectionTheme),
                _SettingsCard(children: [
                  _ThemeSection(
                    themeMode: state.themeMode,
                    onChanged: cubit.setThemeMode,
                  ),
                ]),

                const SizedBox(height: Spacing.lg),

                // ── Tercihler & Yardım ────────────────────────────────────
                _SectionHeader(l10n.settingsSectionPreferences),
                _SettingsCard(children: [
                  _NavRow(
                    icon: Icons.language_rounded,
                    label: l10n.language,
                    trailing: switch (state.locale.languageCode) {
                      'tr' => l10n.turkish,
                      'de' => l10n.german,
                      'es' => l10n.spanish,
                      'ja' => l10n.japanese,
                      'pt' => l10n.portuguese,
                      'fr' => l10n.french,
                      'ru' => l10n.russian,
                      _ => l10n.english,
                    },
                    onTap: () => _showLanguagePicker(
                      context, state, cubit, l10n,
                    ),
                  ),
                  const _RowDivider(),
                  _NavRow(
                    icon: Icons.gradient_rounded,
                    label: l10n.settingsBackgroundTheme,
                    trailing: _paletteLabel(l10n, state.backgroundPalette),
                    onTap: () => _showBackgroundPalettePicker(context, state, cubit, l10n),
                  ),
                ]),

                const SizedBox(height: Spacing.lg),

                // ── Premium ───────────────────────────────────────────────
                _SectionHeader(l10n.settingsSectionPremium),
                _SettingsCard(children: [
                  if (state.adsRemoved) ...[
                    _PremiumRow(
                      icon: Icons.block_rounded,
                      label: l10n.removeAdsPurchased,
                      purchased: true,
                      onTap: () {},
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, 12),
                      child: Text(
                        l10n.removeAdsHintNote,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? ColorTokens.onSurfaceVariantDk
                              : ColorTokens.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ]
                  else ...[
                    _PremiumRow(
                      icon: Icons.block_rounded,
                      label: l10n.removeAdsTitle,
                      trailing: l10n.removeAdsPrice,
                      onTap: () => _purchaseRemoveAds(context, cubit, l10n),
                    ),
                    const _RowDivider(),
                    _NavRow(
                      icon: Icons.restore_rounded,
                      label: l10n.removeAdsRestore,
                      onTap: () => cubit.restorePurchases(),
                    ),
                  ],
                ]),

                const SizedBox(height: Spacing.lg),

                // ── Hakkında ──────────────────────────────────────────────
                _SectionHeader(l10n.settingsSectionAbout),
                _SettingsCard(children: [
                  _NavRow(
                    icon: Icons.share_rounded,
                    label: l10n.settingsShareApp,
                    onTap: () => Share.share('Binarix\'i dene! $_kRateUrl'),
                  ),
                  const _RowDivider(),
                  _NavRow(
                    icon: Icons.star_outline_rounded,
                    label: l10n.settingsRateApp,
                    onTap: () => _launch(_kRateUrl),
                  ),
                  const _RowDivider(),
                  _NavRow(
                    icon: Icons.privacy_tip_outlined,
                    label: l10n.settingsPrivacyPolicy,
                    trailingIcon: Icons.open_in_new_rounded,
                    onTap: () => _launch(_kPrivacyUrl),
                  ),
                ]),

                const SizedBox(height: Spacing.xl),

                // ── Alt bilgi ─────────────────────────────────────────────
                Center(
                  child: Column(
                    children: [
                      Builder(builder: (ctx) {
                        final dark = ctx.findAncestorWidgetOfExactType<MaterialApp>() != null
                            ? Theme.of(ctx).brightness == Brightness.dark
                            : Theme.of(context).brightness == Brightness.dark;
                        final onSurf = dark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
                        final onVar  = dark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
                        return Column(
                          children: [
                            Text('Binarix', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w800, color: onSurf)),
                            const SizedBox(height: 4),
                            Text('${l10n.settingsVersion} $_version', style: AppTextStyles.bodySmall.copyWith(color: onVar.withValues(alpha: 0.55))),
                            const SizedBox(height: 2),
                            Text('© 2026 Logiko.', style: AppTextStyles.bodySmall.copyWith(color: onVar.withValues(alpha: 0.45))),
                          ],
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: Spacing.xl),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Bildirim hatırlatması ──────────────────────────────────────────────────
  Future<void> _toggleReminder(
    BuildContext context,
    SettingsCubit cubit,
    SettingsState state,
    AppLocalizations l10n,
  ) async {
    int? hour;
    int? minute;

    if (!state.reminderEnabled) {
      final initialTime = TimeOfDay(hour: state.reminderHour, minute: state.reminderMinute);
      final pickedTime = await showTimePicker(
            context: context,
            initialTime: initialTime,
            helpText: l10n.dailyReminderTimePickerTitle,
          ) ??
          initialTime;
      hour = pickedTime.hour;
      minute = pickedTime.minute;
    }

    if (!context.mounted) return;
    final granted = await cubit.toggleReminder(
      title:  l10n.dailyReminderNotificationTitle,
      body:   l10n.dailyReminderNotificationBody,
      hour:   hour,
      minute: minute,
    );
    if (!granted && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.dailyReminderPermissionDenied)),
      );
    }
  }

  /// Hatırlatma zaten açıkken saati değiştirmek için.
  Future<void> _pickReminderTime(
    BuildContext context,
    SettingsCubit cubit,
    SettingsState state,
    AppLocalizations l10n,
  ) async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: state.reminderHour, minute: state.reminderMinute),
      helpText: l10n.dailyReminderTimePickerTitle,
    );
    if (pickedTime == null) return;

    await cubit.setReminderTime(
      hour:   pickedTime.hour,
      minute: pickedTime.minute,
      title:  l10n.dailyReminderNotificationTitle,
      body:   l10n.dailyReminderNotificationBody,
    );
  }

  // ── Satın alma ───────────────────────────────────────────────────────────────
  Future<void> _purchaseRemoveAds(
    BuildContext context,
    SettingsCubit cubit,
    AppLocalizations l10n,
  ) async {
    unawaited(FirebaseAnalytics.instance.logEvent(
      name: 'remove_ads_tapped',
      parameters: {'source': 'settings'},
    ));
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.removeAdsConfirmTitle),
        content: Text(l10n.removeAdsConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.removeAdsConfirmCta),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final success = await cubit.purchaseRemoveAds();
    if (!success && context.mounted) {
      showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(l10n.removeAdsFailedTitle),
          content: Text(l10n.removeAdsFailedBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tamam'),
            ),
          ],
        ),
      );
    }
  }


  // ── Dil seçici ──────────────────────────────────────────────────────────────
  void _showLanguagePicker(
    BuildContext context,
    SettingsState state,
    SettingsCubit cubit,
    AppLocalizations l10n,
  ) {
    final isDarkSheet = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkSheet ? ColorTokens.surfaceDk : ColorTokens.surface,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Spacing.radiusXl),
        ),
      ),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Spacing.md, Spacing.sm, Spacing.md, Spacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _SheetHandle(),
              const SizedBox(height: Spacing.md),
              _SheetOption(
                label: '🇹🇷  ${l10n.turkish}',
                selected: state.locale.languageCode == 'tr',
                onTap: () {
                  cubit.setLocale(const Locale('tr'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: Spacing.sm),
              _SheetOption(
                label: '🇬🇧  ${l10n.english}',
                selected: state.locale.languageCode == 'en',
                onTap: () {
                  cubit.setLocale(const Locale('en'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: Spacing.sm),
              _SheetOption(
                label: '🇩🇪  ${l10n.german}',
                selected: state.locale.languageCode == 'de',
                onTap: () {
                  cubit.setLocale(const Locale('de'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: Spacing.sm),
              _SheetOption(
                label: '🇪🇸  ${l10n.spanish}',
                selected: state.locale.languageCode == 'es',
                onTap: () {
                  cubit.setLocale(const Locale('es'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: Spacing.sm),
              _SheetOption(
                label: '🇯🇵  ${l10n.japanese}',
                selected: state.locale.languageCode == 'ja',
                onTap: () {
                  cubit.setLocale(const Locale('ja'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: Spacing.sm),
              _SheetOption(
                label: '🇧🇷  ${l10n.portuguese}',
                selected: state.locale.languageCode == 'pt',
                onTap: () {
                  cubit.setLocale(const Locale('pt'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: Spacing.sm),
              _SheetOption(
                label: '🇫🇷  ${l10n.french}',
                selected: state.locale.languageCode == 'fr',
                onTap: () {
                  cubit.setLocale(const Locale('fr'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: Spacing.sm),
              _SheetOption(
                label: '🇷🇺  ${l10n.russian}',
                selected: state.locale.languageCode == 'ru',
                onTap: () {
                  cubit.setLocale(const Locale('ru'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: Spacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  // ── Arka plan teması seçici ───────────────────────────────────────────────────
  void _showBackgroundPalettePicker(
    BuildContext context,
    SettingsState state,
    SettingsCubit cubit,
    AppLocalizations l10n,
  ) {
    final isDarkSheet = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDarkSheet ? ColorTokens.surfaceDk : ColorTokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Spacing.radiusXl),
        ),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.md, Spacing.sm, Spacing.md, Spacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _SheetHandle(),
              const SizedBox(height: Spacing.md),
              Text(
                l10n.settingsBackgroundTheme,
                style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: Spacing.md),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                mainAxisSpacing: Spacing.sm,
                crossAxisSpacing: Spacing.sm,
                childAspectRatio: 0.78,
                children: [
                  for (final palette in BackgroundPalette.values)
                    _PaletteOption(
                      palette:  palette,
                      label:    _paletteLabel(l10n, palette),
                      selected: state.backgroundPalette == palette,
                      onTap: () {
                        cubit.setBackgroundPalette(palette);
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
              const SizedBox(height: Spacing.sm),
            ],
          ),
        ),
      ),
    );
  }

}

String _paletteLabel(AppLocalizations l10n, BackgroundPalette palette) => switch (palette) {
      BackgroundPalette.vanillaCloud  => l10n.bgPaletteVanillaCloud,
      BackgroundPalette.mintCream     => l10n.bgPaletteMintCream,
      BackgroundPalette.blushPink     => l10n.bgPaletteBlushPink,
      BackgroundPalette.lavenderMist  => l10n.bgPaletteLavenderMist,
      BackgroundPalette.skyBlue       => l10n.bgPaletteSkyBlue,
      BackgroundPalette.peachSorbet   => l10n.bgPalettePeachSorbet,
      BackgroundPalette.sageWhisper   => l10n.bgPaletteSageWhisper,
      BackgroundPalette.sandDune      => l10n.bgPaletteSandDune,
    };

// ── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 2),
      child: Text(text.toUpperCase(), style: AppTextStyles.eyebrow.copyWith(color: onVariant)),
    );
  }
}

// ── Settings Card ─────────────────────────────────────────────────────────────

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: Spacing.brXl,
        boxShadow: Spacing.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

// ── Row Divider ───────────────────────────────────────────────────────────────

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final outline = isDark ? ColorTokens.outlineDk : ColorTokens.outline;
    return Padding(
      padding: const EdgeInsets.only(left: 56),
      child: Divider(height: 1, color: outline),
    );
  }
}

// ── Icon Badge ────────────────────────────────────────────────────────────────

class _IconBadge extends StatelessWidget {
  final IconData icon;
  const _IconBadge(this.icon);

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? ColorTokens.primaryDk : ColorTokens.primary;
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: primary.withValues(alpha: 0.12), borderRadius: Spacing.brSm),
      child: Icon(icon, size: 20, color: primary),
    );
  }
}

// ── Theme Section ─────────────────────────────────────────────────────────────

class _ThemeSection extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeSection({required this.themeMode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n    = AppLocalizations.of(context)!;
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken;

    return Padding(
      padding: const EdgeInsets.all(Spacing.md),
      child: Container(
        padding: const EdgeInsets.all(Spacing.xs),
        decoration: BoxDecoration(color: trackColor, borderRadius: Spacing.brPill),
        child: Row(children: [
          _ThemeTile(
            icon: Icons.light_mode_rounded,
            label: l10n.themeLight,
            selected: themeMode == ThemeMode.light,
            onTap: () => onChanged(ThemeMode.light),
          ),
          _ThemeTile(
            icon: Icons.dark_mode_rounded,
            label: l10n.themeDark,
            selected: themeMode == ThemeMode.dark,
            onTap: () => onChanged(ThemeMode.dark),
          ),
          _ThemeTile(
            icon: Icons.auto_mode_rounded,
            label: l10n.themeSystem,
            selected: themeMode == ThemeMode.system,
            onTap: () => onChanged(ThemeMode.system),
          ),
        ]),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg   = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final selectedFg   = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final unselectedFg = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final fg = selected ? selectedFg : unselectedFg;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticService.instance.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
          decoration: BoxDecoration(
            color: selected ? selectedBg : Colors.transparent,
            borderRadius: Spacing.brPill,
            boxShadow: selected ? Spacing.chipShadow : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: fg),
              const SizedBox(height: 5),
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Nav Row ───────────────────────────────────────────────────────────────────

class _NavRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;
  final IconData? trailingIcon;
  final VoidCallback onTap;

  const _NavRow({
    required this.icon,
    required this.label,
    this.trailing,
    this.trailingIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;

    return InkWell(
      onTap: () { HapticService.instance.selectionClick(); onTap(); },
      borderRadius: Spacing.brLg,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 12),
        child: Row(
          children: [
            _IconBadge(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600, color: onSurface)),
            ),
            if (trailing != null) ...[
              Text(trailing!, style: AppTextStyles.bodySmall.copyWith(color: onVariant, fontWeight: FontWeight.w500)),
              const SizedBox(width: 4),
            ],
            Icon(trailingIcon ?? Icons.chevron_right_rounded, size: 20, color: onVariant.withValues(alpha: 0.6)),
          ],
        ),
      ),
    );
  }
}

// ── Pil Optimizasyonu Uyarısı ─────────────────────────────────────────────────

class _BatteryOptimizationNotice extends StatelessWidget {
  final VoidCallback onTap;
  const _BatteryOptimizationNotice({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final primary   = isDark ? ColorTokens.primaryDk : ColorTokens.primary;
    final l10n      = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, 4, Spacing.md, Spacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _IconBadge(Icons.battery_alert_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.dailyReminderBatteryWarning, style: AppTextStyles.bodySmall.copyWith(color: onVariant)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () { HapticService.instance.selectionClick(); onTap(); },
                  child: Text(l10n.dailyReminderBatteryButton,
                      style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700, color: primary)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Sheet Widgets ──────────────────────────────────────────────────────

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final outline = isDark ? ColorTokens.outlineDk : ColorTokens.outline;
    return Center(
      child: Container(
        width: 36, height: 4,
        decoration: BoxDecoration(color: outline, borderRadius: Spacing.brXs),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SheetOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark       = Theme.of(context).brightness == Brightness.dark;
    final primary      = isDark ? ColorTokens.primaryDk    : ColorTokens.primary;
    final onSurface    = isDark ? ColorTokens.onSurfaceDk  : ColorTokens.onSurface;
    final unselectedBg = isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken;

    return GestureDetector(
      onTap: () { HapticService.instance.selectionClick(); onTap(); },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? primary.withValues(alpha: 0.10) : unselectedBg,
          borderRadius: Spacing.brLg,
          border: Border.all(color: selected ? primary : Colors.transparent, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600, color: selected ? primary : onSurface)),
            ),
            if (selected) Icon(Icons.check_rounded, size: 18, color: primary),
          ],
        ),
      ),
    );
  }
}

// ── Arka Plan Paleti Seçeneği ──────────────────────────────────────────────────

class _PaletteOption extends StatelessWidget {
  final BackgroundPalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PaletteOption({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final primary   = isDark ? ColorTokens.primaryDk   : ColorTokens.primary;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;

    return GestureDetector(
      onTap: () { HapticService.instance.selectionClick(); onTap(); },
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? primary : Colors.transparent,
                  width: 2,
                ),
                boxShadow: Spacing.chipShadow,
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: BubblePalettePreview(palette: palette),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(color: primary, shape: BoxShape.circle),
                        child: const Icon(Icons.check_rounded, size: 12, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.labelSmall.copyWith(
              fontSize:   10,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color:      selected ? onSurface : onVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Premium Row ───────────────────────────────────────────────────────────────

class _PremiumRow extends StatelessWidget {
  final IconData  icon;
  final String    label;
  final String?   trailing;
  final bool      purchased;
  final VoidCallback onTap;

  const _PremiumRow({
    required this.icon,
    required this.label,
    this.trailing,
    this.purchased = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark      = Theme.of(context).brightness == Brightness.dark;
    final primary     = isDark ? ColorTokens.primaryDk    : ColorTokens.primary;
    final onPrimary   = isDark ? ColorTokens.onPrimaryDk  : ColorTokens.onPrimary;
    final onSurface   = isDark ? ColorTokens.onSurfaceDk  : ColorTokens.onSurface;
    final accentColor = purchased
        ? (isDark ? ColorTokens.successColorDk : ColorTokens.successColor)
        : primary;

    return InkWell(
      onTap: purchased ? null : () { HapticService.instance.selectionClick(); onTap(); },
      borderRadius: Spacing.brLg,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: accentColor.withValues(alpha: 0.12), borderRadius: Spacing.brSm),
              child: Icon(icon, size: 20, color: accentColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600, color: purchased ? accentColor : onSurface)),
            ),
            if (trailing != null && !purchased)
              PillBadge(label: trailing!, backgroundColor: primary, foregroundColor: onPrimary),
          ],
        ),
      ),
    );
  }
}


