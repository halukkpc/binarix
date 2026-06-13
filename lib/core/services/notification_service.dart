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
  static const int _defaultReminderHour   = 19;
  static const int _defaultReminderMinute = 0;

  final SharedPreferences _prefs;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  NotificationService(this._prefs);

  /// Bildirim eklentisini başlatır. İzin istemez (Darwin'de
  /// request*Permission bayrakları false) — izin yalnızca kullanıcı
  /// "Evet" dediğinde [requestPermissionAndSchedule] ile istenir.
  Future<void> init() async {
    tz_data.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (_) {
      // Cihaz saat dilimi okunamazsa UTC'de kalınır (DST geçişlerinde
      // hatırlatma saati ~1 saat kayabilir, ama planlama yine çalışır).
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

  /// Ayarlardan kapatıldığında — planlanan bildirimi iptal eder ve
  /// yumuşak diyaloğun bir süre tekrar çıkmaması için zaman damgası bırakır.
  /// Bu, [recordSoftDecline]'daki 2 reddedişlik kalıcı sayacı etkilemez —
  /// kullanıcı burada bir "öneriyi reddetmiyor", aktif bir ayarı kapatıyor.
  Future<void> cancelReminder() async {
    await _plugin.cancel(id: _reminderId);
    await _prefs.setBool(_keyReminderEnabled, false);
    await _prefs.setInt(_keySettingsOffAt, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _scheduleDailyReminder({
    required String title,
    required String body,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, reminderHour, reminderMinute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: _reminderId,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_puzzle_reminder',
          'Günlük Bulmaca Hatırlatması',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
