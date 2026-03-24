import 'package:flutter/material.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../../domain/entities/twilio_configuration.dart';
import '../../domain/repositories/twilio_repository.dart';
import '../../domain/usecases/twilio/get_twilio_configuration.dart';
import '../../domain/usecases/twilio/add_twilio_configuration.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/fcm_sender_service.dart';

class TwilioProvider extends ChangeNotifier {
  final GetTwilioConfiguration getTwilioConfiguration;
  final AddTwilioConfiguration addTwilioConfiguration;
  final TwilioRepository twilioRepository;

  TwilioProvider({
    required this.getTwilioConfiguration,
    required this.addTwilioConfiguration,
    required this.twilioRepository,
  });

  TwilioConfiguration? _configuration;
  bool _isLoading = false;
  String? _error;

  TwilioConfiguration? get configuration => _configuration;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isConfigured => _configuration?.isConfigured ?? false;
  bool get hasPhoneNumbers => _configuration?.hasPhoneNumbers ?? false;

  Future<void> loadTwilioConfiguration() async {
    _setInitialLoading(true);
    _clearError();

    final result = await getTwilioConfiguration(const NoParams());

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
      },
      (configuration) {
        _configuration = configuration;
        notifyListeners();
      },
    );

    _setInitialLoading(false);
  }

  Future<void> addConfiguration(String accountSID, String authToken) async {
    _setInitialLoading(true);
    _clearError();

    final result = await addTwilioConfiguration(
      AddTwilioConfigurationParams(
        accountSID: accountSID,
        authToken: authToken,
      ),
    );

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (success) async {
        if (success) {
          showToast('Twilio configuration added successfully', isError: false);
          await FcmSenderService().sendNotification(
            title: 'Twilio Configuration Added',
            body: 'Twilio configuration was added successfully.',
          );
          // Reload configuration after adding
          await loadTwilioConfiguration();
        } else {
          _setError('Failed to add Twilio configuration');
          _setInitialLoading(false);
        }
      },
    );
  }

  Future<void> disconnectConfiguration() async {
    if (_configuration == null || !_configuration!.isConfigured) {
      _setError('No Twilio configuration to disconnect');
      return;
    }

    _setInitialLoading(true);
    _clearError();

    final accountSID = _configuration!.accountSID!;
    final authToken = _configuration!.authToken!;

    final result = await twilioRepository.disconnectTwilioConfiguration(accountSID, authToken);

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (success) async {
        if (success) {
          showToast('Twilio configuration disconnected successfully', isError: false);
          await FcmSenderService().sendNotification(
            title: 'Twilio Configuration Disconnected',
            body: 'Twilio configuration was disconnected.',
          );
          // Clear configuration and reload
          _configuration = null;
          await loadTwilioConfiguration();
        } else {
          _setError('Failed to disconnect Twilio configuration');
          _setInitialLoading(false);
        }
      },
    );
  }

  Future<void> addPhoneNumber(String accountSID, String authToken, String phoneNumber) async {
    _setInitialLoading(true);
    _clearError();

    final result = await twilioRepository.addTwilioPhoneNumber(accountSID, authToken, phoneNumber);

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (success) async {
        if (success) {
          showToast('Phone number added successfully', isError: false);
          await FcmSenderService().sendNotification(
            title: 'Twilio Phone Number Added',
            body: 'Twilio phone number $phoneNumber was added successfully.',
          );
          await loadTwilioConfiguration();
        } else {
          _setError('Failed to add phone number');
          _setInitialLoading(false);
        }
      },
    );
  }

  Future<void> connectPhoneNumber(String accountSID, String authToken, String phoneNumber) async {
    _setInitialLoading(true);
    _clearError();

    final result = await twilioRepository.connectTwilioPhoneNumber(accountSID, authToken, phoneNumber);

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (success) async {
        if (success) {
          showToast('Phone number connected successfully', isError: false);
          await FcmSenderService().sendNotification(
            title: 'Twilio Phone Number Connected',
            body: 'Twilio phone number $phoneNumber was connected successfully.',
          );
          await loadTwilioConfiguration();
        } else {
          _setError('Failed to connect phone number');
          _setInitialLoading(false);
        }
      },
    );
  }

  Future<void> disconnectPhoneNumber(String accountSID, String authToken, String phoneNumber) async {
    _setInitialLoading(true);
    _clearError();

    final result = await twilioRepository.disconnectTwilioPhoneNumber(accountSID, authToken, phoneNumber);

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (success) async {
        if (success) {
          showToast('Phone number disconnected successfully', isError: false);
          await FcmSenderService().sendNotification(
            title: 'Twilio Phone Number Disconnected',
            body: 'Twilio phone number $phoneNumber was disconnected.',
          );
          await loadTwilioConfiguration();
        } else {
          _setError('Failed to disconnect phone number');
          _setInitialLoading(false);
        }
      },
    );
  }

  void _setInitialLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    showToast(error, isError: true);
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  String _mapFailureToMessage(Failure failure) {
    if (failure is NetworkFailure) {
      return 'No internet connection';
    } else if (failure is ServerFailure) {
      return 'Server error: ${failure.message}';
    } else {
      return 'An unexpected error occurred';
    }
  }

  void showToast(String message, {required bool isError}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: isError ? const Color(AppConstants.errorColor) : const Color(AppConstants.primaryColor),
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}
