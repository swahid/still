import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:still/models/habit.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'dart:async';

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  // Stream to listen to notification taps inside the UI if needed
  static final onNotifications = StreamController<String?>();

  static Future init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // This fires when the user taps the notification
        onNotifications.add(response.payload);
      },
    );

    tz.initializeTimeZones();
  }

  static Future scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'still_channel',
          'Still Nudges',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: payload, // Pass data here (like habit ID)
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  static Future<void> scheduleDailyNudge(Habit habit) async {
    final now = DateTime.now();
    // Set the "Watering Time" to 7:00 AM
    var scheduledDate = DateTime(now.year, now.month, now.day, 7, 0, 0);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      habit.key as int,
      "still.",
      "Time to ${habit.action}. After you ${habit.trigger}...",
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'still_offline_channel',
          'Daily Nudges',
          channelDescription: 'Offline habit reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // This is the "Offline Magic": It repeats daily without network
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: habit.key.toString(),
    );
  }

  // Method to cancel a nudge if a habit is deleted
  static Future cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  static Future<void> requestPermissions() async {
    // For Android 13+
    final androidImplementation = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }

    // For iOS
    await _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  static Future<void> showInstantTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _notifications.show(
      0, // ID
      'Still Test',
      'If you see this, the system is working!',
      notificationDetails,
    );
  }
}
