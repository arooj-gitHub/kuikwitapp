import 'package:flutter/material.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/users_repository.dart';
import '../../domain/usecases/users/get_users.dart';
import 'package:fluttertoast/fluttertoast.dart';

class UsersProvider extends ChangeNotifier {
  final GetUsers getUsers;

  UsersProvider({
    required this.getUsers,
  });

  List<AppUser> _users = [];
  bool _isLoading = false;
  String? _error;
  bool _hasNextPage = false;
  String _searchQuery = '';
  int _cursor = 0;
  final int _limit = 10;

  List<AppUser> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasNextPage => _hasNextPage;

  Future<void> loadUsers({
    String? panelType,
    String? mainSuperAdminId,
    String? query,
    int? roleID,
    int? deletedUsersOnly,
    bool reset = false,
  }) async {
    // Validate required parameters
    if (mainSuperAdminId == null || mainSuperAdminId.isEmpty) {
      _setError('Invalid user data. Please login again.');
      return;
    }

    if (reset) {
      _cursor = 0;
      _users.clear();
    }

    _setInitialLoading(true);
    _clearError();

    final params = GetUsersParams(
      cursor: _cursor,
      limit: _limit,
      roleID: roleID,
      query: query ?? _searchQuery,
      panelType: panelType ?? 'SUPERADMIN',
      mainSuperAdminId: mainSuperAdminId,
      needPage: true,
      deletedUsersOnly: deletedUsersOnly,
    );

    final result = await getUsers(params);

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (usersList) {
        if (reset) {
          _users = usersList.users;
        } else {
          _users.addAll(usersList.users);
        }
        _hasNextPage = usersList.hasNextPage;
        _cursor += _limit;
        _setInitialLoading(false);
        notifyListeners();
      },
    );
  }

  void searchUsers(String query, {String? panelType, String? mainSuperAdminId}) {
    _searchQuery = query;
    loadUsers(
      panelType: panelType,
      mainSuperAdminId: mainSuperAdminId,
      query: query,
      reset: true,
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
}
