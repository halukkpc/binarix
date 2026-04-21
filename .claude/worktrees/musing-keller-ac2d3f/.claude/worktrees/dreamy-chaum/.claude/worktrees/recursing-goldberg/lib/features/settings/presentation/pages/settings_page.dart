import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BinarixScaffold(
      title: l10n.settings,
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            children: [
              SwitchListTile(
                title:    Text(l10n.sound),
                subtitle: Text(l10n.soundDescription),
                value:    state.soundEnabled,
                onChanged: (_) => cubit.toggleSound(),
              ),
              SwitchListTile(
                title:    Text(l10n.haptic),
                subtitle: Text(l10n.hapticDescription),
                value:    state.hapticEnabled,
                onChanged: (_) => cubit.toggleHaptic(),
              ),
              SwitchListTile(
                title:    Text(l10n.colorBlindMode),
                subtitle: Text(l10n.colorBlindModeDescription),
                value:    state.colorBlindMode,
                onChanged: (_) => cubit.toggleColorBlindMode(),
              ),
              const Divider(),
              ListTile(
                title: Text(l10n.theme),
                trailing: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.light,  icon: Icon(Icons.light_mode)),
                    ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.auto_mode)),
                    ButtonSegment(value: ThemeMode.dark,   icon: Icon(Icons.dark_mode)),
                  ],
                  selected: {state.themeMode},
                  onSelectionChanged: (s) => cubit.setThemeMode(s.first),
                ),
              ),
              ListTile(
                title: Text(l10n.language),
                trailing: SegmentedButton<Locale>(
                  segments: [
                    ButtonSegment(value: const Locale('tr'), label: Text(l10n.turkish)),
                    ButtonSegment(value: const Locale('en'), label: Text(l10n.english)),
                  ],
                  selected: {state.locale},
                  onSelectionChanged: (s) => cubit.setLocale(s.first),
                ),
              ),
              const Divider(),
              const ListTile(
                title: Text('Hücre Sembolü'),
                subtitle: Text('Tahtadaki 0 ve 1 için görsel stil'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: SegmentedButton<GameSymbolTheme>(
                  segments: const [
                    ButtonSegment(
                      value: GameSymbolTheme.zeroOne,
                      label: Text('0 / 1'),
                    ),
                    ButtonSegment(
                      value: GameSymbolTheme.sunMoon,
                      icon:  Icon(Icons.wb_sunny, size: 18),
                      label: Text('☀ / ☾'),
                    ),
                    ButtonSegment(
                      value: GameSymbolTheme.blackWhite,
                      icon:  Icon(Icons.circle, size: 14),
                      label: Text('● / ○'),
                    ),
                    ButtonSegment(
                      value: GameSymbolTheme.ox,
                      label: Text('O / X'),
                    ),
                  ],
                  selected: {state.activeSymbolTheme},
                  onSelectionChanged: (s) => cubit.setSymbolTheme(s.first),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
