import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/facebook_page_model.dart';

abstract class FacebookLocalDataSource {
  Future<List<FacebookPageModel>> getConnectedPages();
  Future<void> saveConnectedPage(FacebookPageModel page);
  Future<void> removeConnectedPage(String pageId);
  Future<void> updatePageConnectionStatus(String pageId, bool isConnected);
  Future<String?> getFacebookAccessToken();
  Future<void> saveFacebookAccessToken(String token);
  Future<void> clearFacebookData();
}

class FacebookLocalDataSourceImpl implements FacebookLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );
  
  static const String _facebookAccessTokenKey = 'facebook_access_token';
  static const String _facebookPagesKey = 'facebook_connected_pages';

  FacebookLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<FacebookPageModel>> getConnectedPages() async {
    final pagesJson = sharedPreferences.getString('facebook_connected_pages');
    if (pagesJson != null) {
      final List<dynamic> pagesList = jsonDecode(pagesJson);
      return pagesList.map((json) => FacebookPageModel.fromJson(json)).toList();
    }
    return [];
  }

  @override
  Future<void> saveConnectedPage(FacebookPageModel page) async {
    final pages = await getConnectedPages();
    final existingIndex = pages.indexWhere((p) => p.id == page.id);
    
    if (existingIndex != -1) {
      pages[existingIndex] = page;
    } else {
      pages.add(page);
    }
    
    final pagesJson = jsonEncode(pages.map((p) => p.toJson()).toList());
    await sharedPreferences.setString('facebook_connected_pages', pagesJson);
  }

  @override
  Future<void> removeConnectedPage(String pageId) async {
    final pages = await getConnectedPages();
    pages.removeWhere((page) => page.id == pageId);
    
    final pagesJson = jsonEncode(pages.map((p) => p.toJson()).toList());
    await sharedPreferences.setString('facebook_connected_pages', pagesJson);
  }

  @override
  Future<void> updatePageConnectionStatus(String pageId, bool isConnected) async {
    final pages = await getConnectedPages();
    final pageIndex = pages.indexWhere((p) => p.id == pageId);
    
    if (pageIndex != -1) {
      pages[pageIndex] = FacebookPageModel(
        id: pages[pageIndex].id,
        name: pages[pageIndex].name,
        accessToken: pages[pageIndex].accessToken,
        isSelected: isConnected,
        picture: pages[pageIndex].picture,
      );
      
      final pagesJson = jsonEncode(pages.map((p) => p.toJson()).toList());
      await sharedPreferences.setString('facebook_connected_pages', pagesJson);
    }
  }

  @override
  Future<String?> getFacebookAccessToken() async {
    try {
      // Try secure storage first
      final token = await _secureStorage.read(key: _facebookAccessTokenKey);
      if (token != null) return token;
      
      // Fallback to SharedPreferences for migration
      final oldToken = sharedPreferences.getString('facebook_access_token');
      if (oldToken != null) {
        // Migrate to secure storage
        await _secureStorage.write(key: _facebookAccessTokenKey, value: oldToken);
        await sharedPreferences.remove('facebook_access_token');
        return oldToken;
      }
      return null;
    } catch (e) {
      // Fallback to SharedPreferences on error
      return sharedPreferences.getString('facebook_access_token');
    }
  }

  @override
  Future<void> saveFacebookAccessToken(String token) async {
    try {
      // Save to secure storage
      await _secureStorage.write(key: _facebookAccessTokenKey, value: token);
      // Remove from SharedPreferences if exists
      await sharedPreferences.remove('facebook_access_token');
    } catch (e) {
      // Fallback to SharedPreferences on error
      await sharedPreferences.setString('facebook_access_token', token);
    }
  }

  @override
  Future<void> clearFacebookData() async {
    try {
      // Clear from secure storage
      await _secureStorage.delete(key: _facebookAccessTokenKey);
      await _secureStorage.delete(key: _facebookPagesKey);
    } catch (e) {
      // Ignore errors
    }
    // Also clear from SharedPreferences
    await sharedPreferences.remove('facebook_access_token');
    await sharedPreferences.remove('facebook_connected_pages');
  }
}
