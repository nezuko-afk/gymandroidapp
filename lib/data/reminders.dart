import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/reminders.dart';

/// What the scheduler needs from the platform, so tests can fake it.
abstract class ReminderNotifier {
  /// Asks for the notification permission; true if granted.
  Future<bool> requestPermission();
  Future<void> replaceAll(List<Reminder> reminders);
}

class LocalNotifier implements ReminderNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    await _init();
    await _plugin.cancelAllPendingNotifications();
    final ist = tz.getLocation('Asia/Kolkata');
    for (final r in reminders) {
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        scheduledDate: tz.TZDateTime(ist, r.at.year, r.at.month, r.at.day, r.at.hour, r.at.minute),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'meal_reminders',
            'Meal reminders',
            channelDescription: 'A nudge when a meal has not been logged',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        // Inexact: no special permission, and a few minutes of drift is fine for a nudge.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
