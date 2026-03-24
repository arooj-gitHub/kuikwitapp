import 'package:shared_preferences/shared_preferences.dart';

class HelperFunctions {
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accessToken', userData['accessToken'] ?? '');
    await prefs.setString('refreshToken', userData['refreshToken'] ?? '');
    // Save other fields as needed
    await prefs.setString('userId', userData['id'] ?? '');
    await prefs.setString('username', userData['username'] ?? '');
  }

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('accessToken');
  }
}