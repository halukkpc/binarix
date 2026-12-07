import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/core/widgets/paper/paper_widgets.dart';
import 'package:binarix/features/profile/presentation/pages/profile_page.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';
import 'package:binarix/features/tutorial/tutorial_bloc.dart';
import 'package:binarix/features/tutorial/tutorial_event.dart';
import 'package:binarix/features/tutorial/tutorial_kind.dart';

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
    final p    = PaperPalette.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            final cubit = context.read<SettingsCubit>();
            final reminderTime = TimeOfDay(
              hour: state.reminderHour,
              minute: state.reminderMinute,
            ).format(context);

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                PaperMetrics.gutter, 40, PaperMetrics.gutter, 40,
              ),
              children: [
                PaperMasthead(title: l10n.settings),
                const SizedBox(height: 26),

                // ── Oyun ─────────────────────────────────────────
                PaperSectionLabel(l10n.sectionGame),
                PaperSettingRow(
                  title: l10n.showTimer,
                  subtitle: l10n.showTimerSubtitle,
                  trailing: PaperSwitch(
                    value: state.showTimer,
                    onChanged: (_) => cubit.toggleShowTimer(),
                  ),
                ),
                PaperSettingRow(
                  title: l10n.sound,
                  subtitle: l10n.soundSubtitle,
                  trailing: PaperSwitch(
                    value: state.soundEnabled,
                    onChanged: (_) => cubit.toggleSound(),
                  ),
                ),
                PaperSettingRow(
                  title: l10n.haptic,
                  subtitle: l10n.hapticSubtitle,
                  trailing: PaperSwitch(
                    value: state.hapticEnabled,
                    onChanged: (_) => cubit.toggleHaptic(),
                  ),
                ),
                PaperSettingRow(
                  title: l10n.colorBlindMode,
                  subtitle: l10n.colorBlindSubtitle,
                  trailing: PaperSwitch(
                    value: state.colorBlindMode,
                    onChanged: (_) => cubit.toggleColorBlindMode(),
                  ),
                ),
                const SizedBox(height: 32),

                // ── Görünüm ──────────────────────────────────────
                PaperSectionLabel(l10n.sectionAppearance),
                const SizedBox(height: 14),
                Text(l10n.theme, style: PaperText.strong(p.ink)),
                const SizedBox(height: 10),
                PaperSegmented<ThemeMode>(
                  values: const [ThemeMode.system, ThemeMode.light, ThemeMode.dark],
                  selected: state.themeMode,
                  onChanged: cubit.setThemeMode,
                  builder: (ctx, v, sel) => Text(
                    switch (v) {
                      ThemeMode.light => l10n.themeLight,
                      ThemeMode.dark  => l10n.themeDark,
                      _               => l10n.themeSystem,
                    },
                    maxLines: 1,
                    style: paperSegmentLabel(ctx, sel),
                  ),
                ),
                const SizedBox(height: 18),
                Text(l10n.digitSize, style: PaperText.strong(p.ink)),
                const SizedBox(height: 10),
                PaperSegmented<bool>(
                  values: const [false, true],
                  selected: state.largeDigits,
                  onChanged: cubit.setLargeDigits,
                  builder: (ctx, large, sel) => Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '1',
                        style: PaperText.digit(
                          sel ? p.onInk : p.ink,
                          large ? 22 : 16,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        large ? l10n.digitLarge : l10n.digitNormal,
                        style: paperSegmentLabel(ctx, sel),
                      ),
                    ],
                  ),
                ),
                PaperSettingRow(
                  title: l10n.language,
                  subtitle: switch (state.locale.languageCode) {
                    'tr' => l10n.turkish,
                    'de' => l10n.german,
                    'es' => l10n.spanish,
                    'ja' => l10n.japanese,
                    'pt' => l10n.portuguese,
                    'fr' => l10n.french,
                    'ru' => l10n.russian,
                    _    => l10n.english,
                  },
                  trailing: Icon(Icons.arrow_forward, color: p.ink, size: 22),
                  onTap: () => _showLanguagePicker(context, state, cubit, l10n),
                ),
                const SizedBox(height: 32),

                // ── Hatırlatma ───────────────────────────────────
                PaperSectionLabel(l10n.sectionReminder),
                PaperSettingRow(
                  title: l10n.dailyReminderTitle,
                  subtitle: l10n.dailyReminderSubtitle(reminderTime),
                  onTap: state.reminderEnabled
                      ? () => _pickReminderTime(context, cubit, state, l10n)
                      : null,
                  trailing: PaperSwitch(
                    value: state.reminderEnabled,
                    onChanged: (_) => _toggleReminder(context, cubit, state, l10n),
                  ),
                ),
                if (state.reminderEnabled && !state.batteryOptimizationIgnored)
                  PaperSettingRow(
                    title: l10n.dailyReminderBatteryButton,
                    subtitle: l10n.dailyReminderBatteryWarning,
                    trailing: Icon(Icons.arrow_forward, color: p.ink, size: 22),
                    onTap: cubit.requestIgnoreBatteryOptimizations,
                  ),
                const SizedBox(height: 32),

                // ── Diğer ────────────────────────────────────────
                PaperSectionLabel(l10n.sectionMore),
                PaperSettingRow(
                  title: _stripQuestion(l10n.howToPlay),
                  subtitle: l10n.howToPlaySubtitle,
                  trailing: Icon(Icons.arrow_forward, color: p.ink, size: 22),
                  onTap: () => _showTutorialPicker(context, l10n),
                ),
                PaperSettingRow(
                  title: l10n.profile,
                  subtitle: l10n.profileSubtitle,
                  trailing: Icon(Icons.arrow_forward, color: p.ink, size: 22),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.fadeRoute<void>(
                      const RouteSettings(),
                      (_) => BinarixScaffold(title: l10n.profile, body: const ProfilePage()),
                      duration: const Duration(milliseconds: 250),
                    ),
                  ),
                ),
                if (state.adsRemoved)
                  PaperSettingRow(
                    title: l10n.removeAdsPurchased,
                    subtitle: l10n.removeAdsHintNote,
                    trailing: Icon(Icons.check, color: p.ink, size: 22),
                  )
                else ...[
                  PaperSettingRow(
                    title: l10n.removeAdsTitle,
                    subtitle: l10n.removeAdsPrice,
                    trailing: Icon(Icons.arrow_forward, color: p.ink, size: 22),
                    onTap: () => _purchaseRemoveAds(context, cubit, l10n),
                  ),
                  PaperSettingRow(
                    title: l10n.removeAdsRestore,
                    trailing: Icon(Icons.restore, color: p.ink, size: 22),
                    onTap: () => cubit.restorePurchases(),
                  ),
                ],
                PaperSettingRow(
                  title: l10n.settingsShareApp,
                  trailing: Icon(Icons.ios_share, color: p.ink, size: 22),
                  onTap: () => Share.share('Binarix\'i dene! $_kRateUrl'),
                ),
                PaperSettingRow(
                  title: l10n.settingsRateApp,
                  trailing: Icon(Icons.star_outline, color: p.ink, size: 22),
                  onTap: () => _launch(_kRateUrl),
                ),
                PaperSettingRow(
                  title: l10n.settingsPrivacyPolicy,
                  trailing: Icon(Icons.open_in_new, color: p.ink, size: 22),
                  onTap: () => _launch(_kPrivacyUrl),
                ),
                const SizedBox(height: 36),

                // ── Alt bilgi ────────────────────────────────────
                Center(
                  child: Column(
                    children: [
                      Text('BINARIX', style: PaperText.masthead(p.ink, size: 26)),
                      const SizedBox(height: 6),
                      Text('${l10n.settingsVersion} $_version',
                          style: PaperText.monoStyle(p.muted, size: 11.5)),
                      Text('© 2026 Logiko.', style: PaperText.monoStyle(p.muted, size: 11.5)),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static String _stripQuestion(String s) =>
      s.endsWith('?') ? s.substring(0, s.length - 1) : s;

  // ── Nasıl oynanır ───────────────────────────────────────────────────────────
  void _showTutorialPicker(BuildContext context, AppLocalizations l10n) {
    final bloc = context.read<TutorialBloc>();
    final p = PaperPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(PaperMetrics.gutter, 24, PaperMetrics.gutter, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_stripQuestion(l10n.howToPlay), style: PaperText.headline(p.ink, size: 28)),
              const SizedBox(height: 10),
              PaperRule(color: p.ink),
              const SizedBox(height: 8),
              Text(l10n.tutorialChooseKind, style: PaperText.text(p.muted, size: 14)),
              const SizedBox(height: 16),
              PaperButton(
                label: 'Binarix',
                height: 54,
                onTap: () {
                  Navigator.pop(sheetCtx);
                  bloc.add(const TutorialStarted(force: true, kind: TutorialKind.classic, startPage: 1));
                },
              ),
              const SizedBox(height: 10),
              PaperButton(
                label: 'Binarix+',
                height: 54,
                filled: false,
                onTap: () {
                  Navigator.pop(sheetCtx);
                  bloc.add(const TutorialStarted(force: true, kind: TutorialKind.plus, startPage: 1));
                },
              ),
            ],
          ),
        ),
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
          FilledButton(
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
              child: Text(l10n.infoPanelOk),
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
    final p = PaperPalette.of(context);
    final languages = <(String, String)>[
      ('tr', l10n.turkish),
      ('en', l10n.english),
      ('de', l10n.german),
      ('es', l10n.spanish),
      ('ja', l10n.japanese),
      ('pt', l10n.portuguese),
      ('fr', l10n.french),
      ('ru', l10n.russian),
    ];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      builder: (sheetCtx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(PaperMetrics.gutter, 24, PaperMetrics.gutter, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.language, style: PaperText.headline(p.ink, size: 28)),
              const SizedBox(height: 10),
              PaperRule(color: p.ink),
              for (final (code, name) in languages)
                PaperSettingRow(
                  title: name,
                  trailing: state.locale.languageCode == code
                      ? Icon(Icons.check, color: p.ink, size: 22)
                      : null,
                  onTap: () {
                    cubit.setLocale(Locale(code));
                    Navigator.pop(sheetCtx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
