import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HelperFunctions {
  // Secure storage for sensitive data
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // Keys for secure storage
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userDataKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';

  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';

  // SharedPreferences for non-sensitive data (if needed in future)
  static Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();

  static Future<bool> hasSeenOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_hasSeenOnboardingKey) ?? false;
    } catch (e) {
      return false;
    }
  }

  static Future<void> setHasSeenOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_hasSeenOnboardingKey, true);
    } catch (e) {
    }
  }

  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    try {
      // Save sensitive data to secure storage
      if (userData['accessToken'] != null) {
        await _secureStorage.write(key: _accessTokenKey, value: userData['accessToken']);
      }
      
      // Save refresh token if available
      if (userData['refreshToken'] != null) {
        await _secureStorage.write(key: _refreshTokenKey, value: userData['refreshToken']);
      }
      
      // Convert user data to JSON and save to secure storage
      String userJson = jsonEncode(userData);
      await _secureStorage.write(key: _userDataKey, value: userJson);
      
      // Save login status
      await _secureStorage.write(key: _isLoggedInKey, value: 'true');
    } catch (e) {
      // Don't log sensitive data or errors
      rethrow;
    }
  }

  static Future<bool> checkLoginStatus() async {
    try {
      final token = await _secureStorage.read(key: _accessTokenKey);
      return token != null && token.isNotEmpty;
    } catch (e) {
      // Don't log sensitive errors
      return false;
    }
  }

  static Future<void> clearUserData() async {
    try {
      // Clear secure storage
      await _secureStorage.delete(key: _accessTokenKey);
      await _secureStorage.delete(key: _refreshTokenKey);
      await _secureStorage.delete(key: _userDataKey);
      await _secureStorage.delete(key: _isLoggedInKey);
      
      // Also clear SharedPreferences session keys (not everything)
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('accessToken');
      await prefs.remove('refreshToken');
      await prefs.remove('userData');
      await prefs.remove(_isLoggedInKey);
    } catch (e) {
      // Don't log sensitive errors
    }
  }

  static Future<String?> getAccessToken() async {
    try {
      return await _secureStorage.read(key: _accessTokenKey);
    } catch (e) {
      // Don't log sensitive errors
      // Fallback to SharedPreferences for migration
      try {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('accessToken');
        // Migrate to secure storage if found
        if (token != null) {
          await _secureStorage.write(key: _accessTokenKey, value: token);
          await prefs.remove('accessToken');
        }
        return token;
      } catch (e2) {
        return null;
      }
    }
  }

  static Future<String?> getRefreshToken() async {
    try {
      return await _secureStorage.read(key: _refreshTokenKey);
    } catch (e) {
      // Don't log sensitive errors
      // Fallback to SharedPreferences for migration
      try {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('refreshToken');
        // Migrate to secure storage if found
        if (token != null) {
          await _secureStorage.write(key: _refreshTokenKey, value: token);
          await prefs.remove('refreshToken');
        }
        return token;
      } catch (e2) {
        return null;
      }
    }
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    try {
      final userJson = await _secureStorage.read(key: _userDataKey);
      if (userJson != null) {
        return jsonDecode(userJson) as Map<String, dynamic>;
      }
    } catch (e) {
      // Don't log sensitive errors
    }
    
    // Fallback to SharedPreferences for migration
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('userData');
      if (userJson != null) {
        final userData = jsonDecode(userJson) as Map<String, dynamic>;
        // Migrate to secure storage
        await _secureStorage.write(key: _userDataKey, value: userJson);
        await prefs.remove('userData');
        return userData;
      }
    } catch (e) {
      // Don't log sensitive errors
    }
    
    return null;
  }

  static Future<bool> hasSubscriptionIssue(Map<String, dynamic> userData) async {
    try {
      final plans = userData['plans']?.toString();
      final hasTrialRaw = userData['hasTrial'];
      final stripeStatus = userData['stripe_subscription_status']?.toString() ?? userData['stripeSubscriptionStatus']?.toString();
      
      final noPlan = plans == null || plans == 'null' || plans.isEmpty || plans == 'undefined' || plans == '[]';
      
      // If the user has an active trial, they don't have a subscription issue.
      // Check for multiple possible types of hasTrial (String "1", int 1, or bool true)
      if (hasTrialRaw == "1" || hasTrialRaw == 1 || hasTrialRaw == true || hasTrialRaw?.toString() == "true") {
        return false;
      }

      final isPaymentFailed = stripeStatus == 'unpaid';
      final isPaymentDue = stripeStatus == 'past_due';
      final isSubscriptionCancelled = stripeStatus == 'canceled' && noPlan;
      
      return isPaymentFailed || isPaymentDue || isSubscriptionCancelled || noPlan;
    } catch (e) {
      return false;
    }
  }
}
