import 'package:flutter/material.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/label.dart';
import '../../domain/repositories/labels_repository.dart';
import '../../domain/usecases/labels/get_labels.dart';
import '../../domain/usecases/labels/add_label.dart';
import '../../domain/usecases/labels/update_label.dart';
import '../../domain/usecases/labels/remove_label.dart';
import 'package:fluttertoast/fluttertoast.dart';

class LabelsProvider extends ChangeNotifier {
  final GetLabels getLabels;
  final AddLabel addLabel;
  final UpdateLabel updateLabel;
  final RemoveLabel removeLabel;

  LabelsProvider({
    required this.getLabels,
    required this.addLabel,
    required this.updateLabel,
    required this.removeLabel,
  });

  List<Label> _labels = [];
  bool _isLoading = false;
  String? _error;

  List<Label> get labels => _labels;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadLabels({
    required int mainSuperAdminId,
    required String agentId,
    required String type,
    String? search,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final params = GetLabelsParams(
      mainSuperAdminId: mainSuperAdminId,
      agentId: agentId,
      type: type,
      search: search,
    );

    final result = await getLabels(params);

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (labels) {
        _labels = labels;
        _setInitialLoading(false);
        notifyListeners();
      },
    );
  }

  Future<bool> addNewLabel({
    required int mainSuperAdminId,
    required String agentId,
    required String type,
    required String label,
    required String author,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final params = AddLabelParams(
      mainSuperAdminId: mainSuperAdminId,
      agentId: agentId,
      type: type,
      label: label,
      author: author,
    );

    final result = await addLabel(params);

    return result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
        return false;
      },
      (success) {
        _setInitialLoading(false);
        if (success) {
          showToast('Label added successfully!', isError: false);
        }
        return success;
      },
    );
  }

  Future<bool> editLabel({
    required String labelId,
    required String label,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final result = await updateLabel(UpdateLabelParams(labelId: labelId, label: label));

    return result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
        return false;
      },
      (success) {
        _setInitialLoading(false);
        if (success) {
          showToast('Label updated successfully!', isError: false);
        }
        return success;
      },
    );
  }

  Future<bool> deleteLabel({
    required String labelId,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final result = await removeLabel(labelId);

    return result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
        return false;
      },
      (success) {
        _setInitialLoading(false);
        if (success) {
          showToast('Label removed successfully!', isError: false);
        }
        return success;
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
}
