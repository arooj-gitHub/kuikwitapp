import 'package:graphql_flutter/graphql_flutter.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final GraphQLClient client;

  NotificationRepositoryImpl(this.client);

  /// 1) Save / update device token for this user on backend
  Future<void> registerDeviceToken({
    required String token,
    required String platform, // 'android' | 'ios' | 'web'
  }) async {
    const String mutation = r'''
      mutation RegisterDeviceToken($token: String!, $platform: String!) {
        registerDeviceToken(input: { token: $token, platform: $platform }) {
          success
          error
        }
      }
    ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {
          'token': token,
          'platform': platform,
        },
      ),
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    final data = result.data?['registerDeviceToken'];
    if (data == null || data['success'] != true) {
      throw Exception(data?['error'] ?? 'Failed to register device token');
    }
  }

  /// 2) (Optional) Trigger notification from app -> backend
  Future<void> sendTestNotification({
    required String userId,
    required String title,
    required String body,
  }) async {
    const String mutation = r'''
      mutation SendNotification($userId: ID!, $title: String!, $body: String!) {
        sendNotification(userId: $userId, title: $title, body: $body) {
          success
          error
        }
      }
    ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {
          'userId': userId,
          'title': title,
          'body': body,
        },
      ),
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    final data = result.data?['sendNotification'];
    if (data == null || data['success'] != true) {
      throw Exception(data?['error'] ?? 'Failed to send notification');
    }
  }

  /// 3) Preferred: send notification with a payload map (if backend supports it).
  /// Falls back to title/body-only mutation if payload is not supported.
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    if (data == null || data.isEmpty) {
      return sendTestNotification(userId: userId, title: title, body: body);
    }

    const String mutationWithData = r'''
      mutation SendNotificationWithData($userId: ID!, $title: String!, $body: String!, $data: JSON) {
        sendNotification(userId: $userId, title: $title, body: $body, data: $data) {
          success
          error
        }
      }
    ''';

    try {
      final result = await client.mutate(
        MutationOptions(
          document: gql(mutationWithData),
          variables: {
            'userId': userId,
            'title': title,
            'body': body,
            'data': data,
          },
        ),
      );

      if (result.hasException) {
        throw Exception(result.exception.toString());
      }

      final response = result.data?['sendNotification'];
      if (response == null || response['success'] != true) {
        throw Exception(response?['error'] ?? 'Failed to send notification');
      }
    } catch (_) {
      await sendTestNotification(userId: userId, title: title, body: body);
    }
  }

  @override
  Future<void> unregisterDeviceToken() async {
    const String mutation = r'''
      mutation UnregisterDeviceToken {
        unregisterDeviceToken {
          success
          error
        }
      }
    ''';

    try {
      final result = await client.mutate(
        MutationOptions(
          document: gql(mutation),
        ),
      );

      if (result.hasException) {
        return;
      }

      final data = result.data?['unregisterDeviceToken'];
      if (data == null || data['success'] != true) {
        // Log but don't throw
      }
    } catch (_) {
      // Ignore errors for unregistering to ensure logout still finishes
    }
  }
}