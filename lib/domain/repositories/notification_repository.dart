abstract class NotificationRepository {
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  });

  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  });

  Future<void> sendTestNotification({
    required String userId,
    required String title,
    required String body,
  });
  Future<void> unregisterDeviceToken();
}
