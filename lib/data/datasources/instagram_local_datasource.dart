import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/instagram_page_model.dart';

abstract class InstagramLocalDataSource {
  Future<List<InstagramPageModel>> getConnectedAccounts();
  Future<void> saveConnectedAccount(InstagramPageModel account);
  Future<void> removeConnectedAccount(String accountId);
  Future<void> updateAccountConnectionStatus(String accountId, bool isConnected);
  Future<String?> getInstagramAccessToken();
  Future<void> saveInstagramAccessToken(String token);
  Future<void> clearInstagramData();
}

class InstagramLocalDataSourceImpl implements InstagramLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );
  
  static const String _instagramAccessTokenKey = 'instagram_access_token';
  static const String _instagramAccountsKey = 'instagram_connected_accounts';

  InstagramLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<InstagramPageModel>> getConnectedAccounts() async {
    final accountsJson = sharedPreferences.getString(_instagramAccountsKey);
    if (accountsJson != null) {
      final List<dynamic> accountsList = jsonDecode(accountsJson);
      return accountsList.map((json) => InstagramPageModel.fromJson(json)).toList();
    }
    return [];
  }

  @override
  Future<void> saveConnectedAccount(InstagramPageModel account) async {
    final accounts = await getConnectedAccounts();
    final existingIndex = accounts.indexWhere((a) => a.id == account.id);
    
    if (existingIndex != -1) {
      accounts[existingIndex] = account;
    } else {
      accounts.add(account);
    }
    
    final accountsJson = jsonEncode(accounts.map((a) => a.toJson()).toList());
    await sharedPreferences.setString(_instagramAccountsKey, accountsJson);
  }

  @override
  Future<void> removeConnectedAccount(String accountId) async {
    final accounts = await getConnectedAccounts();
    accounts.removeWhere((account) => account.id == accountId);
    
    final accountsJson = jsonEncode(accounts.map((a) => a.toJson()).toList());
    await sharedPreferences.setString(_instagramAccountsKey, accountsJson);
  }

  @override
  Future<void> updateAccountConnectionStatus(String accountId, bool isConnected) async {
    final accounts = await getConnectedAccounts();
    final accountIndex = accounts.indexWhere((a) => a.id == accountId);
    
    if (accountIndex != -1) {
      accounts[accountIndex] = InstagramPageModel(
        id: accounts[accountIndex].id,
        name: accounts[accountIndex].name,
        accessToken: accounts[accountIndex].accessToken,
        isConnected: isConnected,
        picture: accounts[accountIndex].picture,
      );
      
      final accountsJson = jsonEncode(accounts.map((a) => a.toJson()).toList());
      await sharedPreferences.setString(_instagramAccountsKey, accountsJson);
    }
  }

  @override
  Future<String?> getInstagramAccessToken() async {
    try {
      // Try secure storage first
      final token = await _secureStorage.read(key: _instagramAccessTokenKey);
      if (token != null) return token;
      
      // Fallback to SharedPreferences for migration
      final oldToken = sharedPreferences.getString('instagram_access_token');
      if (oldToken != null) {
        // Migrate to secure storage
        await _secureStorage.write(key: _instagramAccessTokenKey, value: oldToken);
        await sharedPreferences.remove('instagram_access_token');
        return oldToken;
      }
      return null;
    } catch (e) {
      // Fallback to SharedPreferences on error
      return sharedPreferences.getString('instagram_access_token');
    }
  }

  @override
  Future<void> saveInstagramAccessToken(String token) async {
    try {
      // Save to secure storage
      await _secureStorage.write(key: _instagramAccessTokenKey, value: token);
      // Remove from SharedPreferences if exists
      await sharedPreferences.remove('instagram_access_token');
    } catch (e) {
      // Fallback to SharedPreferences on error
      await sharedPreferences.setString('instagram_access_token', token);
    }
  }

  @override
  Future<void> clearInstagramData() async {
    try {
      // Clear from secure storage
      await _secureStorage.delete(key: _instagramAccessTokenKey);
      await _secureStorage.delete(key: _instagramAccountsKey);
    } catch (e) {
      // Ignore errors
    }
    // Also clear from SharedPreferences
    await sharedPreferences.remove('instagram_access_token');
    await sharedPreferences.remove(_instagramAccountsKey);
  }
}
