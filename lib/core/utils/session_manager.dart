import 'package:flutter/material.dart';
import '../../presentation/pages/auth/sign_in_screen.dart';
import 'helper_functions.dart';
import '../services/notification_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void handleSessionExpired() async {
  // Unregister FCM token on session expiry
  await NotificationService().unRegisterTokenOnServer();
  
  await HelperFunctions.clearUserData();
  navigatorKey.currentState?.pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => const SignInScreen()),
    (route) => false,
  );
}
