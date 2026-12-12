import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print("Handling a background message: ${message.messageId}");
    print("Message title: ${message.notification?.title}");
    print("Message body: ${message.notification?.body}");
  }
}

class PushNotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Future<void> initialize() async {
    // 1. Register background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 2. Request permission (Android 13+ and iOS)
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (kDebugMode) {
      print('User notification permission status: ${settings.authorizationStatus}');
    }

    // 3. Get Device FCM Token and save to Firestore
    String? token = await _fcm.getToken();
    if (kDebugMode) {
      print('FCM Device Token: $token');
    }
    await _saveDeviceToken(token);

    // Listen to token refresh
    _fcm.onTokenRefresh.listen((newToken) {
      _saveDeviceToken(newToken);
    });

    // 4. Foreground Message Listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('Foreground notification received: ${message.notification?.title}');
      }
      _saveNotificationToFirestore(
        title: message.notification?.title ?? 'FoodShare Alert',
        body: message.notification?.body ?? '',
        data: message.data,
      );
    });

    // 5. App Opened from Notification Listener
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('App opened from notification: ${message.notification?.title}');
      }
    });

    // 6. Subscribe to default emergency topic
    await subscribeToTopic('emergency_relief');
  }

  static Future<void> _saveDeviceToken(String? token) async {
    if (token == null) return;
    final user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).set({
          'fcmToken': token,
          'lastTokenUpdate': DateTime.now().millisecondsSinceEpoch,
        }, SetOptions(merge: true));
      } catch (e) {
        if (kDebugMode) print('Failed to save FCM token: $e');
      }
    }
  }

  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _fcm.subscribeToTopic(topic);
      if (kDebugMode) print('Subscribed to topic: $topic');
    } catch (e) {
      if (kDebugMode) print('Failed to subscribe to topic $topic: $e');
    }
  }

  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _fcm.unsubscribeFromTopic(topic);
      if (kDebugMode) print('Unsubscribed from topic: $topic');
    } catch (e) {
      if (kDebugMode) print('Failed to unsubscribe from topic $topic: $e');
    }
  }

  static Future<void> _saveNotificationToFirestore({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final notifId = 'notif_${DateTime.now().millisecondsSinceEpoch}';
    try {
      await _firestore.collection('notifications').doc(notifId).set({
        'id': notifId,
        'userId': user.uid,
        'title': title,
        'text': body,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'isRead': false,
        'donationId': data?['donationId'],
      });
    } catch (e) {
      if (kDebugMode) print('Error saving notification doc: $e');
    }
  }

  static Future<void> sendPushNotificationToUser({
    required String targetUserId,
    required String title,
    required String body,
    String? donationId,
  }) async {
    final notifId = 'notif_${DateTime.now().millisecondsSinceEpoch}';
    try {
      await _firestore.collection('notifications').doc(notifId).set({
        'id': notifId,
        'userId': targetUserId,
        'title': title,
        'text': body,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'isRead': false,
        'donationId': donationId,
      });
    } catch (e) {
      if (kDebugMode) print('Error sending push notification record: $e');
    }
  }
}
