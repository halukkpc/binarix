import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:binarix/core/ads/purchase_service.dart';
import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  static const _keySoundEnabled    = 'settings_sound';
  static const _keyHapticEnabled   = 'settings_haptic';
  static const _keyThemeMode       = 'settings_theme';
  static const _keyLocale          = 'settings_locale';
  static const _keyColorBlindMode  = 'settings_color_blind';
  static const _keyShowErrors      = 'settings_show_errors';
  static const _keyShowTimer       = 'settings_show_timer';
  static const _keySymbolTheme     = 'settings_symbol_theme';

  final SharedPreferences _prefs;

  SettingsCubit(this._prefs) : super(const SettingsState()) {
    _load();
    PurchaseService.instance.onAdsRemoved(() {
      emit(state.copyWith(adsRemoved: true));
    });
  }

  void _load() {
    final sound           = _prefs.getBool(_keySoundEnabled)    ?? true;
    final haptic          = _prefs.getBool(_keyHapticEnabled)   ?? true;
    final themeIndex      = _prefs.getInt(_keyThemeMode)        ?? ThemeMode.system.index;
    final localeCode      = _prefs.getString(_keyLocale)        ?? 'tr';
    final colorBlind      = _prefs.getBool(_keyColorBlindMode)  ?? false;
    final showErrors      = _prefs.getBool(_keyShowErrors)      ?? true;
    final showTimer       = _prefs.getBool(_keyShowTimer)       ?? true;
    final symbolThemeIdx  = _prefs.getInt(_keySymbolTheme)      ?? 0;

    AudioService.instance.setEnabled(sound);

    final adsRemoved = PurchaseService.instance.adsRemoved;

    emit(SettingsState(
      soundEnabled:      sound,
      hapticEnabled:     haptic,
      themeMode:         ThemeMode.values[themeIndex],
      locale:            Locale(localeCode),
      colorBlindMode:    colorBlind,
      showErrors:        showErrors,
      showTimer:         showTimer,
      activeSymbolTheme: GameSymbolTheme.values[symbolThemeIdx.clamp(0, GameSymbolTheme.values.length - 1)],
      adsRemoved:        adsRemoved,
    ));
  }

  Future<void> toggleSound() async {
    final next = !state.soundEnabled;
    await _prefs.setBool(_keySoundEnabled, next);
    AudioService.instance.setEnabled(next);
    emit(state.copyWith(soundEnabled: next));
  }

  Future<void> toggleHaptic() async {
    final next = !state.hapticEnabled;
    await _prefs.setBool(_keyHapticEnabled, next);
    emit(state.copyWith(hapticEnabled: next));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setInt(_keyThemeMode, mode.index);
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> setLocale(Locale locale) async {
    await _prefs.setString(_keyLocale, locale.languageCode);
    emit(state.copyWith(locale: locale));
  }

  Future<void> toggleColorBlindMode() async {
    final next = !state.colorBlindMode;
    await _prefs.setBool(_keyColorBlindMode, next);
    emit(state.copyWith(colorBlindMode: next));
  }

  Future<void> toggleShowErrors() async {
    final next = !state.showErrors;
    await _prefs.setBool(_keyShowErrors, next);
    emit(state.copyWith(showErrors: next));
  }

  Future<void> toggleShowTimer() async {
    final next = !state.showTimer;
    await _prefs.setBool(_keyShowTimer, next);
    emit(state.copyWith(showTimer: next));
  }

  Future<void> setSymbolTheme(GameSymbolTheme theme) async {
    await _prefs.setInt(_keySymbolTheme, theme.index);
    emit(state.copyWith(activeSymbolTheme: theme));
  }

  Future<bool> purchaseRemoveAds() =>
      PurchaseService.instance.buyRemoveAds();

  Future<void> restorePurchases() async {
    await PurchaseService.instance.restorePurchases();
    if (PurchaseService.instance.adsRemoved) {
      emit(state.copyWith(adsRemoved: true));
    }
  }
}
