import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Wraps local notifications for due-date loan reminders.
class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> initialize() async {
    if (kIsWeb || _initialized) return;
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  /// Schedules a due-date reminder notification 24 hours before [dueDate]
  /// (or immediately if within 24 hours).
  Future<void> scheduleDueReminder({
    required int notificationId,
    required String itemName,
    required DateTime dueDate,
  }) async {
    if (kIsWeb) return;
    await initialize();

    final reminderTime = dueDate.subtract(const Duration(hours: 24));
    final now = DateTime.now();

    const androidDetails = AndroidNotificationDetails(
      'borrowback_reminders',
      'Loan Due Reminders',
      channelDescription: 'Notifications for upcoming and overdue item returns',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    if (reminderTime.isAfter(now)) {
      await _plugin.zonedSchedule(
        notificationId,
        'Return Reminder: $itemName',
        '$itemName is due tomorrow. Please coordinate return or request an extension.',
        tz.TZDateTime.from(reminderTime, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } else {
      await _plugin.show(
        notificationId,
        'Loan Due Soon: $itemName',
        '$itemName is due on ${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}.',
        details,
      );
    }
  }
}
