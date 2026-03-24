import 'package:flutter/material.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../../domain/entities/package.dart';
import '../../domain/entities/current_subscription.dart';
import '../../domain/usecases/subscription/get_packages_details.dart';
import '../../domain/usecases/subscription/get_current_subscription.dart';
import '../../domain/usecases/subscription/add_payment_method.dart';
import '../../domain/usecases/subscription/remove_payment_method.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SubscriptionProvider extends ChangeNotifier {
  final GetPackagesDetails getPackagesDetails;
  final GetCurrentSubscription getCurrentSubscriptionUsecase;
  final AddPaymentMethod addPaymentMethodUsecase;
  final RemovePaymentMethod removePaymentMethodUsecase;

  SubscriptionProvider({
    required this.getPackagesDetails,
    required this.getCurrentSubscriptionUsecase,
    required this.addPaymentMethodUsecase,
    required this.removePaymentMethodUsecase,
  });

  List<Package> _packages = [];
  CurrentSubscriptionData? _currentSubscriptionData;
  bool _isLoading = false;
  String? _error;

  List<Package> get packages => _packages;
  CurrentSubscriptionData? get currentSubscriptionData => _currentSubscriptionData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPackages() async {
    _setInitialLoading(true);
    _clearError();

    final result = await getPackagesDetails(const NoParams());

    result.fold(
      (failure) => _setError(_mapFailureToMessage(failure)),
      (packages) {
        _packages = packages;
        notifyListeners();
      },
    );

    _setInitialLoading(false);
  }

  Future<void> loadCurrentSubscription({
    required String subscriptionId,
    required String stripeCustomerId,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final result = await getCurrentSubscriptionUsecase(GetCurrentSubscriptionParams(
      subscriptionId: subscriptionId,
      stripeCustomerId: stripeCustomerId,
    ));

    result.fold(
      (failure) => _setError(_mapFailureToMessage(failure)),
      (data) {
        _currentSubscriptionData = data;
        notifyListeners();
      },
    );

    _setInitialLoading(false);
  }

  Future<bool> addPaymentMethod({
    required String stripeCustomerId,
    required String paymentMethodId,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final result = await addPaymentMethodUsecase(AddPaymentMethodParams(
      stripeCustomerId: stripeCustomerId,
      paymentMethodId: paymentMethodId,
    ));

    bool successResult = false;
    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        successResult = false;
      },
      (success) {
        if (success) {
          showToast('Payment method added successfully', isError: false);
        } else {
          showToast('Failed to add payment method', isError: true);
        }
        successResult = success;
      },
    );

    _setInitialLoading(false);
    return successResult;
  }

  Future<bool> removePaymentMethod({
    required String paymentMethodId,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final result = await removePaymentMethodUsecase(RemovePaymentMethodParams(
      paymentMethodId: paymentMethodId,
    ));

    bool successResult = false;
    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        successResult = false;
      },
      (success) {
        if (success) {
          showToast('Payment method removed successfully', isError: false);
        } else {
          showToast('Failed to remove payment method', isError: true);
        }
        successResult = success;
      },
    );

    _setInitialLoading(false);
    return successResult;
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
      return '${failure.message}';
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
      backgroundColor: isError ? const Color(0xFFf83838) : const Color(0xFF01C25F),
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}
