import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// NotificationService [PKG-SAMS-010-005]
// Generates and delivers system notifications: payment reminders,
// attendance updates, registration status alerts, and curriculum claim updates.
class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // SDD: Initializes the notification channels — call from main.dart
  Future<void> initialize() async {
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings =
        InitializationSettings(android: androidInit, iOS: iosInit);
    await _localNotifications.initialize(initSettings);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        showLocalNotification(
          title: message.notification!.title ?? 'SAMS',
          body: message.notification!.body ?? '',
        );
      }
    });
  }

  // SDD: generatePaymentNotification() — Called by TuitionFeeController
  Future<void> showLocalNotification({
    required String title,
    required String body,
    int id = 0,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'sams_channel',
      'SAMS Notifications',
      channelDescription: 'UMPSA SAMS system notifications',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _localNotifications.show(id, title, body, details);
  }

  // SDD: sendNotification() — Sends notification for payment reminders
  // Note: Server-side FCM send requires a backend/Cloud Function.
  // This method stores the notification intent in Firestore for a
  // Cloud Function to pick up and deliver via FCM.
  Future<void> sendPaymentReminder({
    required int studentID,
    required double outstandingAmount,
  }) async {
    // Notification intent stored for Cloud Function delivery
    // Implementation: write to Firestore 'notifications' collection
    // Cloud Function listens on this collection and sends FCM push
    throw UnimplementedError(
        'Server-side FCM send requires Cloud Function setup');
  }

  // Gets the device FCM token for registering with the backend
  Future<String?> getDeviceToken() async {
    return await _fcm.getToken();
  }
}
