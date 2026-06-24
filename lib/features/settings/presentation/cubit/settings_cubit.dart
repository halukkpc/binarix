import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:binarix/core/ads/purchase_service.dart';
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/services/notification_service.dart';
import 'package:binarix/core/theme/background_palette.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  static const _keySoundEnabled      = 'settings_sound';
  static const _keyHapticEnabled     = 'settings_haptic';
  static const _keyThemeMode         = 'settings_theme';
  static const _keyLocale            = 'settings_locale';
  static const _keyColorBlindMode    = 'settings_color_blind';
  static const _keyShowTimer         = 'settings_show_timer';
  static const _keyBackgroundPalette = 'settings_background_palette';
  static const _keyUpdatedAt         = 'settings_updated_at';

  final SharedPreferences _prefs;
  final NotificationService _notifications;

  SettingsCubit(this._prefs, this._notifications) : super(const SettingsState()) {
    _load();
    PurchaseService.instance.onAdsRemoved(() {
      emit(state.copyWith(adsRemoved: true));
    });
  }

  void _load() {
    final sound      = _prefs.getBool(_keySoundEnabled)   ?? true;
    final haptic     = _prefs.getBool(_keyHapticEnabled)  ?? true;
    final themeIndex = _prefs.getInt(_keyThemeMode)       ?? ThemeMode.system.index;
    final localeCode = _prefs.getString(_keyLocale)       ?? 'tr';
    final colorBlind   = _prefs.getBool(_keyColorBlindMode) ?? false;
    final showTimer    = _prefs.getBool(_keyShowTimer)      ?? true;
    final paletteIndex = _prefs.getInt(_keyBackgroundPalette) ?? BackgroundPalette.vanillaCloud.index;

    AudioService.instance.setEnabled(sound);
    HapticService.instance.setEnabled(haptic);

    final adsRemoved = PurchaseService.instance.adsRemoved;

    emit(SettingsState(
      soundEnabled:    sound,
      hapticEnabled:   haptic,
      themeMode:       ThemeMode.values[themeIndex],
      locale:          Locale(localeCode),
      colorBlindMode:  colorBlind,
      showTimer:       showTimer,
      adsRemoved:      adsRemoved,
      reminderEnabled: _notifications.isReminderEnabled,
      reminderHour:    _notifications.reminderHour,
      reminderMinute:  _notifications.reminderMinute,
      backgroundPalette: BackgroundPalette.values[
          paletteIndex.clamp(0, BackgroundPalette.values.length - 1)],
    ));
  }

  /// Senkronizasyonun "son-yazan kazanır" karşılaştırması için yerel ayar
  /// değişiklik zaman damgasını (epoch-ms) günceller. Yalnızca buluta
  /// senkronlanan ayarlar değiştiğinde çağrılır (hatırlatma/reklam hariç).
  Future<void> _touch() =>
      _prefs.setInt(_keyUpdatedAt, DateTime.now().millisecondsSinceEpoch);

  Future<void> toggleSound() async {
    final next = !state.soundEnabled;
    await _prefs.setBool(_keySoundEnabled, next);
    await _touch();
    AudioService.instance.setEnabled(next);
    emit(state.copyWith(soundEnabled: next));
  }

  Future<void> toggleHaptic() async {
    final next = !state.hapticEnabled;
    // Senkron olarak hemen uygula — _ToggleRow'daki dokunma haptiği bu
    // yeni durumu kullanarak tetiklenebilsin (açarken anında geri bildirim).
    HapticService.instance.setEnabled(next);
    await _prefs.setBool(_keyHapticEnabled, next);
    await _touch();
    emit(state.copyWith(hapticEnabled: next));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setInt(_keyThemeMode, mode.index);
    await _touch();
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> setLocale(Locale locale) async {
    await _prefs.setString(_keyLocale, locale.languageCode);
    await _touch();
    emit(state.copyWith(locale: locale));
  }

  Future<void> toggleColorBlindMode() async {
    final next = !state.colorBlindMode;
    await _prefs.setBool(_keyColorBlindMode, next);
    await _touch();
    emit(state.copyWith(colorBlindMode: next));
  }

  Future<void> toggleShowTimer() async {
    final next = !state.showTimer;
    await _prefs.setBool(_keyShowTimer, next);
    await _touch();
    emit(state.copyWith(showTimer: next));
  }

  Future<void> setBackgroundPalette(BackgroundPalette palette) async {
    await _prefs.setInt(_keyBackgroundPalette, palette.index);
    await _touch();
    emit(state.copyWith(backgroundPalette: palette));
  }

  /// Hatırlatma durumunu [NotificationService]'ten yeniden okur.
  /// Oyun içi yumuşak izin diyaloğu durumu değiştirmiş olabileceğinden
  /// Ayarlar sayfası açılırken çağrılır.
  void refreshReminderState() {
    final enabled = _notifications.isReminderEnabled;
    if (enabled != state.reminderEnabled ||
        _notifications.reminderHour   != state.reminderHour ||
        _notifications.reminderMinute != state.reminderMinute) {
      emit(state.copyWith(
        reminderEnabled: enabled,
        reminderHour:    _notifications.reminderHour,
        reminderMinute:  _notifications.reminderMinute,
      ));
    }
  }

  /// Pil optimizasyonu istisna durumunu yeniden okur. Kullanıcı sistem
  /// diyaloğundan dönmüş olabileceğinden Ayarlar sayfası açılırken çağrılır.
  Future<void> refreshBatteryOptimizationState() async {
    final ignored = await _notifications.isIgnoringBatteryOptimizations();
    if (ignored != state.batteryOptimizationIgnored) {
      emit(state.copyWith(batteryOptimizationIgnored: ignored));
    }
  }

  /// Sistemin "Pil optimizasyonundan hariç tut" diyaloğunu açar ve
  /// dönüşte durumu yeniden okur.
  Future<void> requestIgnoreBatteryOptimizations() async {
    await _notifications.requestIgnoreBatteryOptimizations();
    await refreshBatteryOptimizationState();
  }

  /// Günlük bulmaca hatırlatma bildirimini açar/kapatır. Açarken OS
  /// bildirim izni istenir; izin verilmezse `false` döner ve durum
  /// değişmez. [hour]/[minute] verilirse hatırlatma o saate planlanır.
  Future<bool> toggleReminder({
    required String title,
    required String body,
    int? hour,
    int? minute,
  }) async {
    if (state.reminderEnabled) {
      await _notifications.cancelReminder();
      emit(state.copyWith(reminderEnabled: false));
      return true;
    }

    final granted = await _notifications.requestPermissionAndSchedule(
      title: title,
      body: body,
      hour: hour,
      minute: minute,
    );
    if (granted) {
      emit(state.copyWith(
        reminderEnabled: true,
        reminderHour:    _notifications.reminderHour,
        reminderMinute:  _notifications.reminderMinute,
      ));
    }
    return granted;
  }

  /// Hatırlatma saatini değiştirir; hatırlatma açıksa planı yeniden kurar.
  Future<void> setReminderTime({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    await _notifications.updateReminderTime(
      hour: hour,
      minute: minute,
      title: title,
      body: body,
    );
    emit(state.copyWith(reminderHour: hour, reminderMinute: minute));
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
