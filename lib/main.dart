import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'cutoff/service/payment_service.dart';
import 'notification/fcm_service.dart';
import 'notification/local_notification_service.dart';
import 'starts/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  // Firebase initialize
  await Firebase.initializeApp();

  // Background FCM handler
  FirebaseMessaging.onBackgroundMessage(
    FcmService.firebaseMessagingBackgroundHandler,
  );

  // Razorpay key
  await PaymentService.fetchAndSaveRazorpayKey();

  // Local notifications initialize
  await LocalNotificationService.init();

  // IMPORTANT:
  // FcmService.init() ko runApp ke baad call karenge.
  runApp(const MyApp());

  WidgetsBinding.instance.addPostFrameCallback((_) {
    FcmService.init();
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: FcmService.navigatorKey,

      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B6E5D),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
          iconTheme: IconThemeData(
            color: Colors.white,
          ),
        ),
      ),

      home: const SplashScreen(),
    );
  }
}
