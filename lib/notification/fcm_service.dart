import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'local_notification_service.dart';
import '../mainmenu/main_menu.dart';

class FcmService {
  static final FirebaseMessaging messaging = FirebaseMessaging.instance;

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool _initialized = false;

  // =========================================================
  // BACKGROUND MESSAGE HANDLER
  // =========================================================

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {


    debugPrint('📩 FCM: Background message received');
    debugPrint('Message ID: ${message.messageId}');
    debugPrint('Data: ${message.data}');

    final notification = message.notification;

    debugPrint('Title: ${notification?.title}');
    debugPrint('Body: ${notification?.body}');

    // IMPORTANT:
    // Agar FCM me notification payload hai,
    // Android background/terminated state me
    // notification automatically show karega.
    //
    // Yahan manually LocalNotificationService.show()
    // mat karo, warna duplicate notification aa sakti hai.
  }

  // =========================================================
  // INIT
  // =========================================================

  static Future<void> init() async {
    if (_initialized) return;

    _initialized = true;

    debugPrint('🔔 FCM: Initializing...');

    // ---------------------------------------------------------
    // PERMISSION
    // ---------------------------------------------------------

    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('🔔 FCM Permission: ${settings.authorizationStatus}');

    // ---------------------------------------------------------
    // TOKEN
    // ---------------------------------------------------------

    try {
      final token = await messaging.getToken();

      debugPrint('================================');
      debugPrint('🔑 FCM TOKEN: $token');
      debugPrint('================================');

      await messaging.subscribeToTopic('all_users');

      debugPrint('✅ Subscribed to all_users');
    } catch (e, stackTrace) {
      debugPrint('❌ FCM token error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }

    // ---------------------------------------------------------
    // TOKEN REFRESH
    // ---------------------------------------------------------

    messaging.onTokenRefresh.listen((token) {
      debugPrint('🔄 FCM TOKEN REFRESHED: $token');
    });

    // ---------------------------------------------------------
    // LOCAL NOTIFICATION TAP
    // ---------------------------------------------------------

    LocalNotificationService.onNotificationTap = _openNotifications;

    // ---------------------------------------------------------
    // FOREGROUND MESSAGE
    // ---------------------------------------------------------

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint('📩 FCM: FOREGROUND message received');
      debugPrint('Message ID: ${message.messageId}');
      debugPrint('Data: ${message.data}');

      final notification = message.notification;

      debugPrint('Title: ${notification?.title}');

      debugPrint('Body: ${notification?.body}');

      if (notification == null) {
        debugPrint('⚠️ FCM: No notification payload');
        return;
      }

      final id = DateTime.now().millisecondsSinceEpoch.remainder(2147483647);

      await LocalNotificationService.show(
        id: id,
        title: notification.title ?? 'Bodmas Education',
        body: notification.body ?? '',
      );

      debugPrint('✅ FCM: Foreground notification shown');
    });

    // ---------------------------------------------------------
    // BACKGROUND → USER TAPS NOTIFICATION
    // ---------------------------------------------------------

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('👆 FCM: BACKGROUND notification tapped');

      debugPrint('Message ID: ${message.messageId}');

      debugPrint('Data: ${message.data}');

      _openNotifications();
    });

    // ---------------------------------------------------------
    // TERMINATED → USER TAPS NOTIFICATION
    // ---------------------------------------------------------

    try {
      final initialMessage = await messaging.getInitialMessage();

      if (initialMessage != null) {
        debugPrint('🚀 FCM: TERMINATED notification tapped');

        debugPrint('Message ID: ${initialMessage.messageId}');

        debugPrint('Data: ${initialMessage.data}');

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _openNotifications();
        });
      } else {
        debugPrint('ℹ️ FCM: No initial notification');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ FCM: getInitialMessage error: $e');

      debugPrintStack(stackTrace: stackTrace);
    }

    debugPrint('✅ FCM: Initialization complete');
  }

  // =========================================================
  // OPEN NOTIFICATION SCREEN
  // =========================================================

  static void _openNotifications() {
    debugPrint('➡️ FCM: Opening Notifications');

    final navigator = navigatorKey.currentState;

    if (navigator == null) {
      debugPrint('❌ FCM: Navigator not ready');
      return;
    }

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainMenu(initialIndex: 5)),
      (route) => false,
    );
  }
}
