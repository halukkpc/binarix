import 'dart:async';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Günlük bulmaca hatırlatma bildirimlerini yönetir.
///
/// İzin asla ilk açılışta istenmez — yalnızca günlük bulmaca tamamlandıktan
/// sonra gösterilen "yumuşak" uygulama içi diyalogla tetiklenir.
/// "Şimdi değil" seçilirse 7 gün sonra bir kez daha sorulur, ikinci
/// reddedişten sonra kalıcı olarak sessiz kalınır.
class NotificationService {
  static const _keyReminderEnabled = 'notif_reminder_enabled';
  static const _keyDeclineCount    = 'notif_decline_count';
  static const _keyLastDeclinedAt  = 'notif_last_declined_at';
  static const _keySettingsOffAt   = 'notif_settings_off_at';
  static const _keyReminderHour    = 'notif_reminder_hour';
  static const _keyReminderMinute  = 'notif_reminder_minute';

  static const int _reminderId            = 1001;
  static const int _defaultReminderHour   = 20;
  static const int _defaultReminderMinute = 0;

  static const _batteryOptimizationChannel =
      MethodChannel('com.logiko.binarix/battery_optimization');

  final SharedPreferences _prefs;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// [tz.local], cihazın IANA saat dilimine başarıyla ayarlandıysa true.
  /// false ise [_nextScheduledInstant] cihazın UTC ofsetinden hesaplama
  /// yapar — aksi halde tz.local sessizce UTC'de kalır ve hatırlatma
  /// saatlerce (örn. Türkiye'de 3 saat) kayar.
  bool _timezoneDetected = false;

  NotificationService(this._prefs);

  /// Bildirim eklentisini başlatır. İzin istemez (Darwin'de
  /// request*Permission bayrakları false) — izin yalnızca kullanıcı
  /// "Evet" dediğinde [requestPermissionAndSchedule] ile istenir.
  Future<void> init() async {
    tz_data.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
      _timezoneDetected = true;
      debugPrint('[NotificationService] Saat dilimi: ${timezone.identifier}');
    } catch (error) {
      debugPrint(
        '[NotificationService] Saat dilimi tespit edilemedi, cihaz UTC '
        'ofseti kullanılacak: $error',
      );
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(android: androidInit, iOS: darwinInit),
    );
  }

  bool get isReminderEnabled => _prefs.getBool(_keyReminderEnabled) ?? false;

  /// Günlük hatırlatmanın planlandığı saat/dakika (varsayılan 19:00).
  int get reminderHour   => _prefs.getInt(_keyReminderHour)   ?? _defaultReminderHour;
  int get reminderMinute => _prefs.getInt(_keyReminderMinute) ?? _defaultReminderMinute;

  /// Günlük bulmaca tamamlandıktan sonra yumuşak izin diyaloğu
  /// gösterilmeli mi?
  bool get shouldShowSoftPrompt {
    if (isReminderEnabled) return false;

    // Kullanıcı hatırlatmayı Ayarlar'dan az önce kapattıysa, hemen ardından
    // aynı diyalogla tekrar sorulmaz (bu, 2 reddedişlik kalıcı sayaca
    // dahil edilmez — bkz. [cancelReminder]).
    final settingsOffMs = _prefs.getInt(_keySettingsOffAt);
    if (settingsOffMs != null) {
      final settingsOff = DateTime.fromMillisecondsSinceEpoch(settingsOffMs);
      if (DateTime.now().difference(settingsOff).inDays < 7) return false;
    }

    final declineCount = _prefs.getInt(_keyDeclineCount) ?? 0;
    if (declineCount == 0) return true;
    if (declineCount >= 2) return false;

    final lastDeclinedMs = _prefs.getInt(_keyLastDeclinedAt);
    if (lastDeclinedMs == null) return true;
    final lastDeclined = DateTime.fromMillisecondsSinceEpoch(lastDeclinedMs);
    return DateTime.now().difference(lastDeclined).inDays >= 7;
  }

  /// "Şimdi değil" — bir sonraki sorma denemesi için durumu kaydeder.
  Future<void> recordSoftDecline() async {
    final declineCount = _prefs.getInt(_keyDeclineCount) ?? 0;
    await _prefs.setInt(_keyDeclineCount, declineCount + 1);
    await _prefs.setInt(_keyLastDeclinedAt, DateTime.now().millisecondsSinceEpoch);
    unawaited(FirebaseAnalytics.instance.logEvent(
      name: 'reminder_declined',
      parameters: {'decline_count': declineCount + 1},
    ));
  }

  /// "Evet" — OS bildirim iznini ister, verilirse [hour]:[minute]'da
  /// (verilmezse önceden kaydedilmiş/varsayılan saatte) her gün günlük
  /// bulmaca hatırlatmasını planlar.
  Future<bool> requestPermissionAndSchedule({
    required String title,
    required String body,
    int? hour,
    int? minute,
  }) async {
    bool granted = true;

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      granted = await androidImpl.requestNotificationsPermission() ?? false;
      if (granted) {
        // Tam zamanlı alarm izni (Android 12+ "Alarmlar ve hatırlatıcılar").
        // Verilmezse [_resolveScheduleMode] inexactAllowWhileIdle'a düşer.
        await androidImpl.requestExactAlarmsPermission();
      }
    }

    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosImpl != null) {
      granted = await iosImpl.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    if (!granted) return false;

    if (hour != null && minute != null) {
      await _prefs.setInt(_keyReminderHour, hour);
      await _prefs.setInt(_keyReminderMinute, minute);
    }
    await _scheduleDailyReminder(title: title, body: body);
    await _prefs.setBool(_keyReminderEnabled, true);
    unawaited(FirebaseAnalytics.instance.logEvent(name: 'reminder_enabled'));
    return true;
  }

  /// Hatırlatma saatini günceller. Hatırlatma açıksa planı yeniden kurar.
  Future<void> updateReminderTime({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    await _prefs.setInt(_keyReminderHour, hour);
    await _prefs.setInt(_keyReminderMinute, minute);
    if (isReminderEnabled) {
      await _scheduleDailyReminder(title: title, body: body);
    }
  }

  /// Hatırlatma zaten açıksa, bildirim metnini güncel içerikle (örn. güncel
  /// streak sayısı veya "streak kırıldı" mesajıyla) yeniden planlar. İzin
  /// durumunu değiştirmez, kapalıyken hiçbir şey yapmaz.
  Future<void> refreshReminderContent({
    required String title,
    required String body,
  }) async {
    if (!isReminderEnabled) return;
    await _scheduleDailyReminder(title: title, body: body);
  }

  /// Ayarlardan kapatıldığında — planlanan bildirimi iptal eder ve
  /// yumuşak diyaloğun bir süre tekrar çıkmaması için zaman damgası bırakır.
  /// Bu, [recordSoftDecline]'daki 2 reddedişlik kalıcı sayacı etkilemez —
  /// kullanıcı burada bir "öneriyi reddetmiyor", aktif bir ayarı kapatıyor.
  Future<void> cancelReminder() async {
    await _plugin.cancel(id: _reminderId);
    await _prefs.setBool(_keyReminderEnabled, false);
    await _prefs.setInt(_keySettingsOffAt, DateTime.now().millisecondsSinceEpoch);
    unawaited(FirebaseAnalytics.instance.logEvent(name: 'reminder_disabled'));
  }

  /// Uygulama pil optimizasyonundan hariç tutulmuş mu?
  ///
  /// Yalnızca Android'de anlamlıdır — OEM Doze/pil optimizasyonu, planlanan
  /// günlük hatırlatma alarmının sessizce hiç tetiklenmemesine yol açabilir.
  /// Diğer platformlarda bu kısıtlama olmadığından her zaman true döner.
  Future<bool> isIgnoringBatteryOptimizations() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      final result = await _batteryOptimizationChannel
          .invokeMethod<bool>('isIgnoringBatteryOptimizations');
      return result ?? true;
    } catch (error) {
      debugPrint('[NotificationService] Pil optimizasyonu durumu okunamadı: $error');
      return true;
    }
  }

  /// Sistemin "Pil optimizasyonundan hariç tut" diyaloğunu açar.
  Future<void> requestIgnoreBatteryOptimizations() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _batteryOptimizationChannel
          .invokeMethod('requestIgnoreBatteryOptimizations');
    } catch (error) {
      debugPrint('[NotificationService] Pil optimizasyonu diyaloğu açılamadı: $error');
    }
  }

  /// Bir sonraki [reminderHour]:[reminderMinute] anını hesaplar.
  ///
  /// Saat dilimi tespit edilebildiyse `tz.local` (IANA bölgesi, DST'yi doğru
  /// yönetir) kullanılır. Tespit başarısız olduysa (bkz. [init]), cihazın
  /// `DateTime` ofsetinden hesaplanan mutlak ana karşılık gelen bir UTC
  /// [tz.TZDateTime] döndürülür — böylece `tz.local`'in sessizce UTC'de
  /// kalması, hatırlatmanın cihazın UTC ofsetine göre saatlerce kaymasına
  /// yol açmaz.
  tz.TZDateTime _nextScheduledInstant() {
    if (_timezoneDetected) {
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, reminderHour, reminderMinute,
      );
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      return scheduled;
    }

    final localNow = DateTime.now();
    var localScheduled = DateTime(
      localNow.year, localNow.month, localNow.day, reminderHour, reminderMinute,
    );
    if (!localScheduled.isAfter(localNow)) {
      localScheduled = localScheduled.add(const Duration(days: 1));
    }
    return tz.TZDateTime.from(localScheduled.toUtc(), tz.UTC);
  }

  Future<void> _scheduleDailyReminder({
    required String title,
    required String body,
  }) async {
    final scheduled = _nextScheduledInstant();
    final scheduleMode = await _resolveScheduleMode();

    await _plugin.zonedSchedule(
      id: _reminderId,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_puzzle_reminder',
          'Günlük Bulmaca Hatırlatması',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: scheduleMode,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    final pending = await _plugin.pendingNotificationRequests();
    debugPrint(
      '[NotificationService] Planlandı: $scheduled (id: $_reminderId, '
      'mod: $scheduleMode), bekleyen bildirim sayısı: ${pending.length}',
    );
  }

  /// SCHEDULE_EXACT_ALARM verildiyse [AndroidScheduleMode.exactAllowWhileIdle]
  /// — uygulama arka planda kapatılmış olsa bile bildirim broadcast'i
  /// garantili teslim edilir. Verilmediyse (kullanıcı Ayarlar'dan "Alarmlar
  /// ve hatırlatıcılar"ı reddetti/kapattı) [AndroidScheduleMode.inexactAllowWhileIdle]'a
  /// düşülür — aksi halde zonedSchedule [ExactAlarmPermissionException] fırlatır.
  Future<AndroidScheduleMode> _resolveScheduleMode() async {
    if (kIsWeb || !Platform.isAndroid) return AndroidScheduleMode.exactAllowWhileIdle;

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final canScheduleExact =
        await androidImpl?.canScheduleExactNotifications() ?? false;
    return canScheduleExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }
}
