import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';


import 'package:binarix/app/routes.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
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
            color: ColorTokens.primary,
          ),
        ),
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final cubit = context.read<SettingsCubit>();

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
                  _ToggleRow(
                    icon: Icons.volume_up_rounded,
                    label: l10n.sound,
                    value: state.soundEnabled,
                    onTap: cubit.toggleSound,
                  ),
                  const _RowDivider(),
                  _ToggleRow(
                    icon: Icons.vibration_rounded,
                    label: l10n.haptic,
                    value: state.hapticEnabled,
                    onTap: cubit.toggleHaptic,
                  ),
                  const _RowDivider(),
                  _ToggleRow(
                    icon: Icons.remove_red_eye_outlined,
                    label: l10n.colorBlindMode,
                    value: state.colorBlindMode,
                    onTap: cubit.toggleColorBlindMode,
                  ),
                  const _RowDivider(),
                  _ToggleRow(
                    icon: Icons.error_outline_rounded,
                    label: l10n.showErrors,
                    value: state.showErrors,
                    onTap: cubit.toggleShowErrors,
                  ),
                  const _RowDivider(),
                  _ToggleRow(
                    icon: Icons.timer_outlined,
                    label: l10n.showTimer,
                    value: state.showTimer,
                    onTap: cubit.toggleShowTimer,
                  ),
                ]),

                const SizedBox(height: Spacing.lg),

                // ── Bildirimler ───────────────────────────────────────────
                _SectionHeader(l10n.settingsSectionNotifications),
                _SettingsCard(children: [
                  _ToggleRow(
                    icon: Icons.notifications_active_outlined,
                    label: l10n.dailyReminderToggleLabel,
                    value: state.reminderEnabled,
                    onTap: () => _toggleReminder(context, cubit, state, l10n),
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
                    trailing: state.locale.languageCode == 'tr'
                        ? l10n.turkish
                        : l10n.english,
                    onTap: () => _showLanguagePicker(
                      context, state, cubit, l10n,
                    ),
                  ),
                  const _RowDivider(),
                  _NavRow(
                    icon: Icons.help_outline_rounded,
                    label: l10n.tutorialSelectTitle,
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.tutorial),
                  ),
                ]),

                const SizedBox(height: Spacing.lg),

                // ── Premium ───────────────────────────────────────────────
                _SectionHeader(l10n.settingsSectionPremium),
                _SettingsCard(children: [
                  if (state.adsRemoved)
                    _PremiumRow(
                      icon: Icons.block_rounded,
                      label: l10n.removeAdsPurchased,
                      purchased: true,
                      onTap: () {},
                    )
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
                      Text(
                        'Binarix',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${l10n.settingsVersion} $_version',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '© 2026 Logiko.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                        ),
                      ),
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
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cs.surface,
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
            ],
          ),
        ),
      ),
    );
  }

}

// ── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 2),
      child: Text(
        text,
        style: AppTextStyles.labelSmall.copyWith(
          color: cs.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

// ── Settings Card ─────────────────────────────────────────────────────────────

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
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
    return Padding(
      padding: const EdgeInsets.only(left: 56),
      child: Divider(
        height: 1,
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }
}

// ── Icon Badge ────────────────────────────────────────────────────────────────

class _IconBadge extends StatelessWidget {
  final IconData icon;
  const _IconBadge(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: ColorTokens.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: ColorTokens.primary),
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
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(Spacing.md),
      child: Row(children: [
        _ThemeTile(
          icon: Icons.light_mode_rounded,
          label: l10n.themeLight,
          selected: themeMode == ThemeMode.light,
          onTap: () => onChanged(ThemeMode.light),
        ),
        const SizedBox(width: 8),
        _ThemeTile(
          icon: Icons.dark_mode_rounded,
          label: l10n.themeDark,
          selected: themeMode == ThemeMode.dark,
          onTap: () => onChanged(ThemeMode.dark),
        ),
        const SizedBox(width: 8),
        _ThemeTile(
          icon: Icons.auto_mode_rounded,
          label: l10n.themeSystem,
          selected: themeMode == ThemeMode.system,
          onTap: () => onChanged(ThemeMode.system),
        ),
      ]),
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
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticService.instance.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? ColorTokens.primary : cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 22,
                color: selected ? cs.onPrimary : cs.onSurfaceVariant,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? cs.onPrimary : cs.onSurfaceVariant,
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
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        HapticService.instance.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(Spacing.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: 12,
        ),
        child: Row(
          children: [
            _IconBadge(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ),
            if (trailing != null) ...[
              Text(
                trailing!,
                style: AppTextStyles.bodySmall.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Icon(
              trailingIcon ?? Icons.chevron_right_rounded,
              size: 20,
              color: cs.onSurfaceVariant.withValues(alpha: 0.6),
            ),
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
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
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
                Text(
                  l10n.dailyReminderBatteryWarning,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    HapticService.instance.selectionClick();
                    onTap();
                  },
                  child: Text(
                    l10n.dailyReminderBatteryButton,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: ColorTokens.primary,
                    ),
                  ),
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
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(2),
        ),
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
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () {
        HapticService.instance.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: selected
              ? ColorTokens.primary.withValues(alpha: 0.10)
              : cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? ColorTokens.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: selected ? ColorTokens.primary : cs.onSurface,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_rounded, size: 18, color: ColorTokens.primary),
          ],
        ),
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
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: purchased
          ? null
          : () {
              HapticService.instance.selectionClick();
              onTap();
            },
      borderRadius: BorderRadius.circular(Spacing.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: (purchased ? Colors.green : ColorTokens.primary)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 20,
                color: purchased ? Colors.green : ColorTokens.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: purchased ? Colors.green : cs.onSurface,
                ),
              ),
            ),
            if (trailing != null && !purchased)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ColorTokens.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  trailing!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Toggle Row ────────────────────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final VoidCallback onTap;

  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        // Sıra önemli: "Dokunsal geri bildirim" anahtarının kendisi için
        // önce onTap() çalışıp HapticService._enabled güncellensin, sonra
        // selectionClick() güncel duruma göre tetiklensin (açarken anında
        // geri bildirim, kapatırken sessizlik).
        onTap();
        HapticService.instance.selectionClick();
      },
      borderRadius: BorderRadius.circular(Spacing.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: 12,
        ),
        child: Row(
          children: [
            _IconBadge(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ),
            _MiniToggle(value: value),
          ],
        ),
      ),
    );
  }
}

// ── Mini Toggle ───────────────────────────────────────────────────────────────

class _MiniToggle extends StatelessWidget {
  final bool value;
  const _MiniToggle({required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 30,
      height: 17,
      decoration: BoxDecoration(
        color: value ? ColorTokens.primary : cs.outlineVariant,
        borderRadius: BorderRadius.circular(9),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.all(2.5),
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

