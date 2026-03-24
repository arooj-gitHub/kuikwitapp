import 'package:flutter/material.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/canned_response.dart';
import '../../domain/repositories/canned_responses_repository.dart';
import '../../domain/usecases/canned_responses/get_canned_responses.dart';
import '../../domain/usecases/canned_responses/add_canned_response.dart';
import '../../domain/usecases/canned_responses/update_canned_response.dart';
import '../../domain/usecases/canned_responses/delete_canned_response.dart';
import 'package:fluttertoast/fluttertoast.dart';

class CannedResponsesProvider extends ChangeNotifier {
  final GetCannedResponses getCannedResponses;
  final AddCannedResponse addCannedResponse;
  final UpdateCannedResponse updateCannedResponse;
  final DeleteCannedResponse deleteCannedResponse;

  CannedResponsesProvider({
    required this.getCannedResponses,
    required this.addCannedResponse,
    required this.updateCannedResponse,
    required this.deleteCannedResponse,
  });

  List<CannedResponse> _responses = [];
  bool _isLoading = false;
  String? _error;

  List<CannedResponse> get responses => _responses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCannedResponses({
    required String mainSuperAdminId,
    required String agentId,
    required String type,
    String? search,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final params = GetCannedResponsesParams(
      mainSuperAdminId: mainSuperAdminId,
      agentId: agentId,
      type: type,
      search: search,
    );

    final result = await getCannedResponses(params);

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (responses) {
        _responses = responses;
        _setInitialLoading(false);
        notifyListeners();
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
      backgroundColor: isError ? const Color(0xFFf83838) : const Color(0xFF01C25F),
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  Future<bool> addNewCannedResponse({
    required int mainSuperAdminId,
    required String agentId,
    required String type,
    required String short,
    required String long,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final params = AddCannedResponseParams(
      mainSuperAdminId: mainSuperAdminId,
      agentId: agentId,
      type: type,
      short: short,
      long: long,
    );

    final result = await addCannedResponse(params);

    return result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
        return false;
      },
      (success) {
        _setInitialLoading(false);
        if (success) {
          showToast('Canned response added successfully!', isError: false);
        }
        return success;
      },
    );
  }

  Future<bool> updateExistingCannedResponse({
    required String id,
    required String short,
    required String long,
    required String type,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final params = UpdateCannedResponseParams(
      responseId: id,
      short: short,
      long: long,

    );

    final result = await updateCannedResponse(params);

    return result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
        return false;
      },
      (success) {
        _setInitialLoading(false);
        if (success) {
          showToast('Canned response updated successfully!', isError: false);
        }
        return success;
      },
    );
  }

  Future<bool> deleteExistingCannedResponse({
    required String id,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final params = DeleteCannedResponseParams(
      id: id,
    );

    final result = await deleteCannedResponse(params);

    return result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
        return false;
      },
      (success) {
        _setInitialLoading(false);
        if (success) {
          showToast('Canned response deleted successfully!', isError: false);
        }
        return success;
      },
    );
  }
}
