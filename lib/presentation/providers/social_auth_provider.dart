import 'package:flutter/material.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../core/utils/helper_functions.dart';
import '../../core/services/notification_service.dart';

class SocialAuthProvider extends ChangeNotifier {
  final AuthRepository authRepository;

  SocialAuthProvider({required this.authRepository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  Future<bool> loginWithGoogle() async {
    _setLoading(true);
    _setError(null);

    final result = await authRepository.loginWithGoogle();

    return result.fold(
      (failure) {print(failure);
        _setError("1");
        _setLoading(false);
        return false;
      },
      (user) async {
        await _saveUserDataAndRegister(user);
        _setLoading(false);
        return true;
      },
    );
  }

  Future<bool> loginWithFacebook() async {
    _setLoading(true);
    _setError(null);

    final result = await authRepository.loginWithFacebook();

    return result.fold(
      (failure) {
        _setError("sone");
        _setLoading(false);
        return false;
      },
      (user) async {
        await _saveUserDataAndRegister(user);
        _setLoading(false);
        return true;
      },
    );
  }

  Future<bool> loginWithInstagram() async {
    _setLoading(true);
    _setError(null);

    final result = await authRepository.loginWithInstagram();

    return result.fold(
      (failure) {
        _setError("2");
        _setLoading(false);
        return false;
      },
      (user) async {
        await _saveUserDataAndRegister(user);
        _setLoading(false);
        return true;
      },
    );
  }

  Future<void> _saveUserDataAndRegister(dynamic user) async {
    // We expect user to be a UserModel or Entity that can be converted to Map for saveUserData
    // Since saveUserData takes Map<String, dynamic>, we might need to handle that.
    // However, HelperFunctions.saveUserData is designed for the raw JSON from GraphQL.
    // If we have a UserModel, we should call toJson().
    
    // Check if user has a toJson method
    try {
      final json = (user as dynamic).toJson();
      await HelperFunctions.saveUserData(json);
      // Register FCM token
      await NotificationService().registerTokenOnServer();
    } catch (e) {
      debugPrint("Error saving user data: $e");
    }
  }
}
