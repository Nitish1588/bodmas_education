import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin plugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');

    await plugin.initialize(
      settings: const InitializationSettings(
        android: android,
      ),
    );

    await plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Test Notification
  static Future<void> showTestNotification() async {
    await plugin.show(
      id: 999,
      title: "📚 Bodmas Education",
      body: "Notification working successfully 🚀",
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'meeting_channel',
          'Meeting Reminder',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  /// Test Notification after 5 sec
  static Future<void> showTestNotificationAfter5Sec() async {
    await Future.delayed(const Duration(seconds: 5));

    await plugin.show(
      id: 999,
      title: "📚 Bodmas Education",
      body: "5 second test successful 🚀",
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'meeting_channel',
          'Meeting Reminder',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  static Future<void> scheduleMeetingReminder({
    required int id,
    required DateTime meetingTime,
    required String course,
  }) async {
    final oneHourBefore = meetingTime.subtract(
      const Duration(hours: 1),
    );

    final thirtyMinBefore = meetingTime.subtract(
      const Duration(minutes: 30),
    );

    if (oneHourBefore.isAfter(DateTime.now())) {
      await plugin.zonedSchedule(
        id: id,
        title: "📚 Bodmas Education",
        body: "$course starts in 1 hour",
        scheduledDate: tz.TZDateTime.from(
          oneHourBefore,
          tz.local,
        ),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'meeting_channel',
            'Meeting Reminder',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode:
        AndroidScheduleMode.exactAllowWhileIdle,
      );
    }

    if (thirtyMinBefore.isAfter(DateTime.now())) {
      await plugin.zonedSchedule(
        id: id + 1000,
        title: "⏰ Upcoming Meeting",
        body: "$course starts in 30 minutes",
        scheduledDate: tz.TZDateTime.from(
          thirtyMinBefore,
          tz.local,
        ),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'meeting_channel',
            'Meeting Reminder',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode:
        AndroidScheduleMode.exactAllowWhileIdle,
      );
    }

    await plugin.zonedSchedule(
      id: id + 2000,
      title: "🎥 Meeting Started",
      body: "Your meeting is live now.",
      scheduledDate: tz.TZDateTime.from(
        meetingTime,
        tz.local,
      ),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'meeting_channel',
          'Meeting Reminder',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode:
      AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}