import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../di/injection_container.dart';
import '../../domain/repositories/notification_repository.dart';

/// Global background handler for FCM (must be top-level function)
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // You can do minimal work here only. We delegate to AwesomeNotifications.
  try {
    await AwesomeNotifications().initialize(
      'resource://mipmap/ic_launcher',
      [
        NotificationChannel(
          channelKey: 'kuikwit_channel',
          channelName: 'KuikWit Notifications',
          channelDescription: 'General notifications for KuikWit',
          importance: NotificationImportance.High,
          channelShowBadge: true,
          defaultColor: const Color(0xFF4D1277),
          ledColor: Colors.white,
        ),
      ],
    );

    final data = message.data;
    String title = message.notification?.title ?? data['title'] ?? 'Notification';
    final body = message.notification?.body ?? data['body'] ?? '';

    // If title is generic, try to find a better one in data
    if (title.toLowerCase() == 'new message' || title.toLowerCase() == 'notification') {
      title = data['customerName']?.toString() ?? 
              data['senderName']?.toString() ?? 
              data['username']?.toString() ?? 
              title;
    }

    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: 'kuikwit_channel',
        title: title,
        body: body,
        largeIcon: 'resource://mipmap/ic_launcher',
        notificationLayout: NotificationLayout.Default,
        payload: data.map((key, value) => MapEntry(key, value.toString())),
      ),
    );
  } catch (e) {
    debugPrint('🔴 [BG Notification] Error: $e');
  }
}

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // 1) Configure Awesome Notifications
    await AwesomeNotifications().initialize(
      'resource://mipmap/ic_launcher',
      [
        NotificationChannel(
          channelKey: 'kuikwit_channel',
          channelName: 'KuikWit Notifications',
          channelDescription: 'General notifications for KuikWit',
          importance: NotificationImportance.High,
          channelShowBadge: true,
          defaultColor: const Color(0xFF4D1277),
          ledColor: Colors.white,
        ),
      ],
      debug: !kReleaseMode,
    );

    // Request notification permissions (iOS + Android 13+)
    await _requestPermissions();

    // 2) Configure FCM
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Foreground messages
    FirebaseMessaging.onMessage.listen(_onMessageForeground);

    // Notification tapped when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_onNotificationTap);

    _initialized = true;
  }

  Future<void> _requestPermissions() async {
    final isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }

    if (Platform.isIOS) {
      await _fcm.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
    }
  }

  Future<String?> getFcmToken() async {
    try {
      final token = await _fcm.getToken();
      debugPrint('✅ [FCM] Token: $token');
      return token;
    } catch (e) {
      debugPrint('🔴 [FCM] getToken error: $e');
      return null;
    }
  }

  /// Registers the current device token on the backend
  Future<void> registerTokenOnServer() async {
    try {
      final token = await getFcmToken();
      if (token != null) {
        final platform = Platform.isAndroid ? 'android' : Platform.isIOS ? 'ios' : 'web';
        await sl<NotificationRepository>().registerDeviceToken(
          token: token,
          platform: platform,
        );
        debugPrint('✅ [FCM] Token registered on server');
      }
    } catch (e) {
      debugPrint('🔴 [FCM] registerTokenOnServer error: $e');
    }
  }

  /// Unregisters the current device token from the backend and deletes it locally
  Future<void> unRegisterTokenOnServer() async {
    try {
      // 1. Unregister from backend
      await sl<NotificationRepository>().unregisterDeviceToken();
      debugPrint('✅ [FCM] Token unregistered from backend');

      // 2. Delete FCM token locally (forces a new token for the next user)
      await _fcm.deleteToken();
      debugPrint('✅ [FCM] Token deleted locally');
    } catch (e) {
      debugPrint('🔴 [FCM] unRegisterTokenOnServer error: $e');
    }
  }

  void _onMessageForeground(RemoteMessage message) {
    final data = message.data;
    String title = message.notification?.title ?? data['title'] ?? 'Notification';
    final body = message.notification?.body ?? data['body'] ?? '';

    // If title is generic, try to find a better one in data
    if (title.toLowerCase() == 'new message' || title.toLowerCase() == 'notification') {
      title = data['customerName']?.toString() ?? 
              data['senderName']?.toString() ?? 
              data['username']?.toString() ?? 
              title;
    }

    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: 'kuikwit_channel',
        title: title,
        body: body,
        largeIcon: 'resource://mipmap/ic_launcher',
        notificationLayout: NotificationLayout.Default,
        payload: data.map((key, value) => MapEntry(key, value.toString())),
      ),
    );
  }

  void _onNotificationTap(RemoteMessage message) {
    // Handle navigation based on message.data['type'] etc.
    debugPrint('🔔 [ON TAP] data = ${message.data}');
    // Example:
    // if (message.data['type'] == 'chat') { openChat(message.data['chatId']); }
  }

  void showLocalNotification({
    required String title,
    required String body,
    Map<String, String>? payload,
  }) {
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: 'kuikwit_channel',
        title: title,
        body: body,
        largeIcon: 'resource://mipmap/ic_launcher',
        notificationLayout: NotificationLayout.Default,
        payload: payload,
      ),
    );
  }
}