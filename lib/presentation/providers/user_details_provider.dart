import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/errors/failures.dart';
import '../../domain/repositories/user_details_repository.dart';
import '../../domain/usecases/user_details/get_all_pages.dart';
import '../../domain/usecases/user_details/get_specific_pages.dart';
import '../../domain/usecases/user_details/update_user.dart';

class UserDetailsProvider extends ChangeNotifier {
  final GetSpecificPages getSpecificPages;
  final GetAllPages getAllPages;
  final UpdateUser updateUser;

  UserDetailsProvider({
    required this.getSpecificPages,
    required this.getAllPages,
    required this.updateUser,
  });

  // State variables
  List<Map<String, dynamic>> _assignedPages = [];
  List<Map<String, dynamic>> _availablePages = [];
  bool _isLoadingAssignedPages = false;
  bool _isLoadingAllPages = false;
  bool _isSaving = false;
  String? _error;

  // Getters
  List<Map<String, dynamic>> get assignedPages => _assignedPages;
  List<Map<String, dynamic>> get availablePages => _availablePages;
  bool get isLoadingAssignedPages => _isLoadingAssignedPages;
  bool get isLoadingAllPages => _isLoadingAllPages;
  bool get isSaving => _isSaving;
  String? get error => _error;

  /// Load pages assigned to a specific user
  Future<void> loadAssignedPages(List<String> idArray) async {
    if (idArray.isEmpty) {
      _assignedPages = [];
      notifyListeners();
      return;
    }

    _isLoadingAssignedPages = true;
    _error = null;
    notifyListeners();

    final params = GetSpecificPagesParams(idArray: idArray);
    final result = await getSpecificPages(params);

    result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
        _isLoadingAssignedPages = false;
        showToast(_error!, isError: true);
        notifyListeners();
      },
      (pages) {
        _assignedPages = pages;
        _isLoadingAssignedPages = false;
        _error = null;
        notifyListeners();
      },
    );
  }

  /// Load all available pages for selection
  Future<void> loadAllPages({
    required int mainSuperAdminId,
    String source = 'all',
    bool onlySelected = true,
  }) async {
    _isLoadingAllPages = true;
    _error = null;
    notifyListeners();

    final params = GetAllPagesParams(
      mainSuperAdminId: mainSuperAdminId,
      source: source,
      onlySelected: onlySelected,
    );
    final result = await getAllPages(params);

    result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
        _isLoadingAllPages = false;
        showToast(_error!, isError: true);
        notifyListeners();
      },
      (pages) {
        _availablePages = pages;
        _isLoadingAllPages = false;
        _error = null;
        notifyListeners();
      },
    );
  }

  /// Update user details
  Future<bool> saveUserChanges({
    required String id,
    String? username,
    String? pseudonym,
    String? picture,
    String? number,
    int? status,
    int? agentlimitchatassign,
    int? agentcommentlimit,
    List<String>? pages,
    List<String>? commentPages,
    String? plans,
    int? mainSuperAdminId,
  }) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    final params = UpdateUserParams(
      id: id,
      username: username,
      pseudonym: pseudonym,
      picture: picture,
      number: number,
      status: status,
      agentlimitchatassign: agentlimitchatassign,
      agentcommentlimit: agentcommentlimit,
      pages: pages,
      commentPages: commentPages,
      plans: plans,
      mainSuperAdminId: mainSuperAdminId,
    );

    final result = await updateUser(params);

    bool success = false;
    result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
        _isSaving = false;
        showToast(_error!, isError: true);
        notifyListeners();
      },
      (data) {
        _isSaving = false;
        _error = null;
        success = true;
        showToast('User details updated successfully', isError: false);
        notifyListeners();
      },
    );

    return success;
  }

  /// Clear error state
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Map failures to user-friendly messages
  String _mapFailureToMessage(Failure failure) {
    if (failure is NetworkFailure) {
      return 'No internet connection';
    } else if (failure is ServerFailure) {
      return failure.message;
    } else {
      return 'An unexpected error occurred';
    }
  }

  /// Show toast message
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
