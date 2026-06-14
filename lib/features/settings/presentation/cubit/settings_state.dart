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
  final bool      reminderEnabled;
  final int       reminderHour;
  final int       reminderMinute;
  final bool      batteryOptimizationIgnored;

  const SettingsState({
    this.soundEnabled    = true,
    this.hapticEnabled   = true,
    this.themeMode       = ThemeMode.system,
    this.locale          = const Locale('tr'),
    this.colorBlindMode  = false,
    this.showErrors      = true,
    this.showTimer       = true,
    this.adsRemoved      = false,
    this.reminderEnabled = false,
    this.reminderHour    = 19,
    this.reminderMinute  = 0,
    this.batteryOptimizationIgnored = true,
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
    bool?      reminderEnabled,
    int?       reminderHour,
    int?       reminderMinute,
    bool?      batteryOptimizationIgnored,
  }) {
    return SettingsState(
      soundEnabled:    soundEnabled    ?? this.soundEnabled,
      hapticEnabled:   hapticEnabled   ?? this.hapticEnabled,
      themeMode:       themeMode       ?? this.themeMode,
      locale:          locale          ?? this.locale,
      colorBlindMode:  colorBlindMode  ?? this.colorBlindMode,
      showErrors:      showErrors      ?? this.showErrors,
      showTimer:       showTimer       ?? this.showTimer,
      adsRemoved:      adsRemoved      ?? this.adsRemoved,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour:    reminderHour    ?? this.reminderHour,
      reminderMinute:  reminderMinute  ?? this.reminderMinute,
      batteryOptimizationIgnored:
          batteryOptimizationIgnored ?? this.batteryOptimizationIgnored,
    );
  }

  @override
  List<Object?> get props => [
    soundEnabled, hapticEnabled, themeMode, locale,
    colorBlindMode, showErrors, showTimer, adsRemoved, reminderEnabled,
    reminderHour, reminderMinute, batteryOptimizationIgnored,
  ];
}
