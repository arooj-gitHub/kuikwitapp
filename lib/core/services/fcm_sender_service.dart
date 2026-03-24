import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FcmSenderService {
  FcmSenderService._internal();
  static final FcmSenderService _instance = FcmSenderService._internal();
  factory FcmSenderService() => _instance;

  final String _projectId = 'kuikwit-app';
  final _scopes = ['https://www.googleapis.com/auth/firebase.messaging'];

  Future<String?> _getAccessToken() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/kuikwit-app-firebase.json');
      final Map<String, dynamic> accountCredentials = json.decode(jsonString);

      final credentials = ServiceAccountCredentials.fromJson(accountCredentials);

      final client = http.Client();
      final AccessToken token = await obtainAccessCredentialsViaServiceAccount(
        credentials,
        _scopes,
        client,
      ).then((value) {
        client.close();
        return value.accessToken;
      });

      return token.data;
    } catch (e) {
      debugPrint('🔴 [FcmSenderService] Error obtaining access token: $e');
      return null;
    }
  }

  Future<void> sendNotification({
    required String title,
    required String body,
    String? topic,
    String? token,
  }) async {
    try {
      final String? accessToken = await _getAccessToken();
      if (accessToken == null) return;

      // Use the device token if provided, else rely on a topic or you can send to this device itself,
      // but usually we send to the current device token to notify the user.
      String? targetToken = token;
      if (targetToken == null && topic == null) {
        targetToken = await FirebaseMessaging.instance.getToken();
        if (targetToken == null) return;
      }

      final String endpoint = 'https://fcm.googleapis.com/v1/projects/$_projectId/messages:send';

      final Map<String, dynamic> message = {
        'message': {
          if (targetToken != null) 'token': targetToken,
          if (topic != null) 'topic': topic,
          'notification': {
            'title': title,
            'body': body,
          },
          'android': {
            'priority': 'high',
            'notification': {
              'channel_id': 'kuikwit_channel',
              'click_action': 'FLUTTER_NOTIFICATION_CLICK'
            }
          },
          'apns': {
            'payload': {
              'aps': {
                'sound': 'default'
              }
            }
          },
          'data': {
            'click_action': 'FLUTTER_NOTIFICATION_CLICK',
            'type': 'system'
          }
        }
      };

      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: json.encode(message),
      );

      if (response.statusCode == 200) {
        debugPrint('✅ [FcmSenderService] Notification sent successfully');
      } else {
        debugPrint('🔴 [FcmSenderService] Error sending notification: ${response.body}');
      }
    } catch (e) {
      debugPrint('🔴 [FcmSenderService] Exception sending notification: $e');
    }
  }
}
