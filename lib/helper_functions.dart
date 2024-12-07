import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:kuikwit/models/users_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HelperFunctions {
  static void saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();

    // Save the access token
    await prefs.setString('accessToken', userData['accessToken']);
    // Convert user data to JSON and save
    String userJson = jsonEncode(User.fromJson(userData).toJson());
    await prefs.setString('userData', userJson);
    if (kDebugMode) {
      print('User data saved successfully.');
    }
  }

  static Future<bool> checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('accessToken');  // Retrieve the saved token
    return token != null;  // Return true if token exists, otherwise false
  }

  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print('User data cleared from SharedPreferences.');
  }
}
