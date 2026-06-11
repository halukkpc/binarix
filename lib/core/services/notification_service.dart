import 'package:flutter_local_notifications/flutter_local_notifications.dart';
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

  static const int _reminderId   = 1001;
  static const int _reminderHour = 19;

  final SharedPreferences _prefs;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  NotificationService(this._prefs);

  /// Bildirim eklentisini başlatır. İzin istemez (Darwin'de
  /// request*Permission bayrakları false) — izin yalnızca kullanıcı
  /// "Evet" dediğinde [requestPermissionAndSchedule] ile istenir.
  Future<void> init() async {
    tz_data.initializeTimeZones();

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

  /// Günlük bulmaca tamamlandıktan sonra yumuşak izin diyaloğu
  /// gösterilmeli mi?
  bool get shouldShowSoftPrompt {
    if (isReminderEnabled) return false;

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

  /// "Evet" — OS bildirim iznini ister, verilirse her gün ~19:00'da
  /// günlük bulmaca hatırlatmasını planlar.
  Future<bool> requestPermissionAndSchedule({
    required String title,
    required String body,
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

    await _scheduleDailyReminder(title: title, body: body);
    await _prefs.setBool(_keyReminderEnabled, true);
    return true;
  }

  Future<void> _scheduleDailyReminder({
    required String title,
    required String body,
  }) async {
    final now = DateTime.now();
    var scheduled = DateTime(now.year, now.month, now.day, _reminderHour);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: _reminderId,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduled, tz.UTC),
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
