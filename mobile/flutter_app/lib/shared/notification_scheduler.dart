import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

class NotificationScheduler {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _plugin.initialize(settings);
    _initialized = true;
  }

  static Future<void> scheduleSessionReminders({
    required String sessionId,
    required String title,
    required DateTime startsAt,
  }) async {
    if (!_initialized) await initialize();

    final tzStartsAt = tz.TZDateTime.from(startsAt, tz.local);

    // Reminder 1: 1 hour before
    final oneHourBefore = tzStartsAt.subtract(const Duration(hours: 1));
    if (oneHourBefore.isAfter(tz.TZDateTime.now(tz.local))) {
      await _plugin.zonedSchedule(
        sessionId.hashCode,
        'Starting soon: $title',
        'Your session starts in 1 hour',
        oneHourBefore,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'session_reminders',
            'Session Reminders',
            channelDescription: 'Reminders for upcoming sessions',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    }

    // Reminder 2: 15 minutes before
    final fifteenMinBefore = tzStartsAt.subtract(const Duration(minutes: 15));
    if (fifteenMinBefore.isAfter(tz.TZDateTime.now(tz.local))) {
      await _plugin.zonedSchedule(
        sessionId.hashCode + 1,
        'Almost time: $title',
        'Your session starts in 15 minutes — get ready!',
        fifteenMinBefore,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'session_reminders',
            'Session Reminders',
            channelDescription: 'Reminders for upcoming sessions',
            importance: Importance.max,
            priority: Priority.max,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  static Future<void> cancelSessionReminders(String sessionId) async {
    await _plugin.cancel(sessionId.hashCode);
    await _plugin.cancel(sessionId.hashCode + 1);
  }

  static Future<void> cancelAllReminders() async {
    await _plugin.cancelAll();
  }
}
