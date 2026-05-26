import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'package:binarix/core/constants/enums.dart';

class SettingsState extends Equatable {
  final bool            soundEnabled;
  final bool            hapticEnabled;
  final ThemeMode       themeMode;
  final Locale          locale;
  final bool            colorBlindMode;
  final GameSymbolTheme activeSymbolTheme;
  final bool            showErrors;
  final bool            showTimer;

  const SettingsState({
    this.soundEnabled       = true,
    this.hapticEnabled      = true,
    this.themeMode          = ThemeMode.system,
    this.locale             = const Locale('tr'),
    this.colorBlindMode     = false,
    this.activeSymbolTheme  = GameSymbolTheme.zeroOne,
    this.showErrors         = true,
    this.showTimer          = true,
  });

  SettingsState copyWith({
    bool?            soundEnabled,
    bool?            hapticEnabled,
    ThemeMode?       themeMode,
    Locale?          locale,
    bool?            colorBlindMode,
    GameSymbolTheme? activeSymbolTheme,
    bool?            showErrors,
    bool?            showTimer,
  }) {
    return SettingsState(
      soundEnabled:      soundEnabled      ?? this.soundEnabled,
      hapticEnabled:     hapticEnabled     ?? this.hapticEnabled,
      themeMode:         themeMode         ?? this.themeMode,
      locale:            locale            ?? this.locale,
      colorBlindMode:    colorBlindMode    ?? this.colorBlindMode,
      activeSymbolTheme: activeSymbolTheme ?? this.activeSymbolTheme,
      showErrors:        showErrors        ?? this.showErrors,
      showTimer:         showTimer         ?? this.showTimer,
    );
  }

  @override
  List<Object?> get props => [
    soundEnabled, hapticEnabled, themeMode, locale, colorBlindMode, activeSymbolTheme, showErrors, showTimer,
  ];
}
