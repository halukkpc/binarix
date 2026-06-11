import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SettingsState extends Equatable {
  final bool      soundEnabled;
  final bool      hapticEnabled;
  final ThemeMode themeMode;
  final Locale    locale;
  final bool      colorBlindMode;
  final bool      showErrors;
  final bool      showTimer;
  final bool      adsRemoved;

  const SettingsState({
    this.soundEnabled   = true,
    this.hapticEnabled  = true,
    this.themeMode      = ThemeMode.system,
    this.locale         = const Locale('tr'),
    this.colorBlindMode = false,
    this.showErrors     = true,
    this.showTimer      = true,
    this.adsRemoved     = false,
  });

  SettingsState copyWith({
    bool?      soundEnabled,
    bool?      hapticEnabled,
    ThemeMode? themeMode,
    Locale?    locale,
    bool?      colorBlindMode,
    bool?      showErrors,
    bool?      showTimer,
    bool?      adsRemoved,
  }) {
    return SettingsState(
      soundEnabled:   soundEnabled   ?? this.soundEnabled,
      hapticEnabled:  hapticEnabled  ?? this.hapticEnabled,
      themeMode:      themeMode      ?? this.themeMode,
      locale:         locale         ?? this.locale,
      colorBlindMode: colorBlindMode ?? this.colorBlindMode,
      showErrors:     showErrors     ?? this.showErrors,
      showTimer:      showTimer      ?? this.showTimer,
      adsRemoved:     adsRemoved     ?? this.adsRemoved,
    );
  }

  @override
  List<Object?> get props => [
    soundEnabled, hapticEnabled, themeMode, locale,
    colorBlindMode, showErrors, showTimer, adsRemoved,
  ];
}
