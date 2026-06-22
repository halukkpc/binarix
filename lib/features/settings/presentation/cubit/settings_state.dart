import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'package:binarix/core/theme/background_palette.dart';

class SettingsState extends Equatable {
  final bool      soundEnabled;
  final bool      hapticEnabled;
  final ThemeMode themeMode;
  final Locale    locale;
  final bool      colorBlindMode;
  final bool      showTimer;
  final bool      adsRemoved;
  final bool      reminderEnabled;
  final int       reminderHour;
  final int       reminderMinute;
  final bool      batteryOptimizationIgnored;
  final BackgroundPalette backgroundPalette;

  const SettingsState({
    this.soundEnabled    = true,
    this.hapticEnabled   = true,
    this.themeMode       = ThemeMode.system,
    this.locale          = const Locale('tr'),
    this.colorBlindMode  = false,
    this.showTimer       = true,
    this.adsRemoved      = false,
    this.reminderEnabled = false,
    this.reminderHour    = 19,
    this.reminderMinute  = 0,
    this.batteryOptimizationIgnored = true,
    this.backgroundPalette = BackgroundPalette.vanillaCloud,
  });

  SettingsState copyWith({
    bool?      soundEnabled,
    bool?      hapticEnabled,
    ThemeMode? themeMode,
    Locale?    locale,
    bool?      colorBlindMode,
    bool?      showTimer,
    bool?      adsRemoved,
    bool?      reminderEnabled,
    int?       reminderHour,
    int?       reminderMinute,
    bool?      batteryOptimizationIgnored,
    BackgroundPalette? backgroundPalette,
  }) {
    return SettingsState(
      soundEnabled:    soundEnabled    ?? this.soundEnabled,
      hapticEnabled:   hapticEnabled   ?? this.hapticEnabled,
      themeMode:       themeMode       ?? this.themeMode,
      locale:          locale          ?? this.locale,
      colorBlindMode:  colorBlindMode  ?? this.colorBlindMode,
      showTimer:       showTimer       ?? this.showTimer,
      adsRemoved:      adsRemoved      ?? this.adsRemoved,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour:    reminderHour    ?? this.reminderHour,
      reminderMinute:  reminderMinute  ?? this.reminderMinute,
      batteryOptimizationIgnored:
          batteryOptimizationIgnored ?? this.batteryOptimizationIgnored,
      backgroundPalette: backgroundPalette ?? this.backgroundPalette,
    );
  }

  @override
  List<Object?> get props => [
    soundEnabled, hapticEnabled, themeMode, locale,
    colorBlindMode, showTimer, adsRemoved, reminderEnabled,
    reminderHour, reminderMinute, batteryOptimizationIgnored,
    backgroundPalette,
  ];
}
