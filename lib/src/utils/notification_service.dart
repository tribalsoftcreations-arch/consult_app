import 'package:consult/src/pages/job_details_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'navigation_service.dart';
import 'dart:convert';



class NotificationService {
  
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static void _handleMessage(RemoteMessage message) {
  _handleMessageFromData(message.data);
}


static Future<void> _initLocalNotifications() async {
  const android = AndroidInitializationSettings('@mipmap/ic_launcher');

  const settings = InitializationSettings(
    android: android,
  );

  await _localNotifications.initialize(
    settings,
    onDidReceiveNotificationResponse: (response) {

      if (response.payload != null) {
        final data = jsonDecode(response.payload!);
        _handleMessageFromData(data);
      }
    },
  );
}


static Future<void> _showLocalNotification(RemoteMessage message) async {

  const androidDetails = AndroidNotificationDetails(
    'jobs_channel',
    'Job Notifications',
    importance: Importance.max,
    priority: Priority.high,
  );

  const details = NotificationDetails(android: androidDetails);

  await _localNotifications.show(
    message.hashCode,
    message.notification?.title,
    message.notification?.body,
    details,
    payload: jsonEncode(message.data),
  );
}

static void _handleMessageFromData(Map<String, dynamic> data) {

  final jobId = data['jobId'];

  if (jobId != null) {
    NavigationService.navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => JobDetailsScreen(job: jobId),
      ),
    );
  }
}





  static Future<void> init() async {

await _initLocalNotifications();


FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  _showLocalNotification(message);
});

    /// When app opened from terminated state
RemoteMessage? initialMessage =
    await FirebaseMessaging.instance.getInitialMessage();

if (initialMessage != null) {
  _handleMessage(initialMessage);
}

FirebaseMessaging.onMessageOpenedApp.listen((message) {
  _handleMessage(message);
});


    /// 1️⃣ Request permission
    NotificationSettings settings =
        await _messaging.requestPermission();

    if (settings.authorizationStatus ==
        AuthorizationStatus.authorized) {

      /// 2️⃣ Get FCM token FIRST
      String? token = await _messaging.getToken();

      print("FCM TOKEN: $token");

      /// 3️⃣ NOW subscribe to topic
      if (token != null) {
        await _messaging.subscribeToTopic('jobs');
        print("Subscribed to jobs topic ✅");
      }
    }

    /// 4️⃣ Local notification setup
    const android =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(android: android);

    await _localNotifications.initialize(initSettings);

    /// 5️⃣ Foreground listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showNotification(message);
    });
  }

  static Future<void> _showNotification(RemoteMessage message) async {

    const androidDetails = AndroidNotificationDetails(
      'job_notifications',
      'Job Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      0,
      message.notification?.title,
      message.notification?.body,
      details,
    );
  }
}
