import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

  static VoidCallback? onNotificationTap;

  static Future<void> init() async {
    debugPrint('🔔 LocalNotificationService: Initializing...');

    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');

      const settings = InitializationSettings(android: android);

      const channel = AndroidNotificationChannel(
        'bodmas_notification',
        'Bodmas Notification',
        description: 'Bodmas Education notifications',
        importance: Importance.max,
        playSound: true,
      );

      final androidPlugin = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      await androidPlugin?.createNotificationChannel(channel);

      final initialized = await plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (response) {
          debugPrint(
            '👆 Local notification tapped: '
            'id=${response.id}',
          );

          onNotificationTap?.call();
        },
      );

      debugPrint('✅ LocalNotificationService initialized: $initialized');
    } catch (e, stackTrace) {
      debugPrint('❌ LocalNotificationService initialization failed: $e');

      debugPrintStack(stackTrace: stackTrace);
    }
  }

  static Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'bodmas_notification',
        'Bodmas Notification',
        channelDescription: 'Bodmas Education notifications',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        icon: 'ic_notification',
      );

      const details = NotificationDetails(android: androidDetails);

      await plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
        payload: 'notification',
      );

      debugPrint('✅ Notification displayed');
    } catch (e, stackTrace) {
      debugPrint('❌ Notification error: $e');

      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
