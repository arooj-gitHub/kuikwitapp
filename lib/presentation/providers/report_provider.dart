import 'package:flutter/material.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/report_tabular_data.dart';
import '../../domain/entities/report_graphical_data.dart';
import '../../domain/usecases/report/get_report_chat_tabular_data.dart';
import '../../domain/usecases/report/get_report_chat_counts_per_page_graphical_data.dart';

class ReportProvider extends ChangeNotifier {
  final GetReportChatTabularData getReportChatTabularData;
  final GetReportChatCountsPerPageGraphicalData getReportChatCountsPerPageGraphicalData;

  ReportProvider({
    required this.getReportChatTabularData,
    required this.getReportChatCountsPerPageGraphicalData,
  });

  ReportTabularDataList? _tabularData;
  List<ReportGraphicalData> _graphicalData = [];
  
  bool _isLoading = false;
  String? _error;

  ReportTabularDataList? get tabularData => _tabularData;
  List<ReportGraphicalData> get graphicalData => _graphicalData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadTabularData({
    required String agentId,
    required int mainSuperAdminId,
    required String start,
    required String end,
    required String source,
    String? type,
    int? cursor,
    required int limit,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final result = await getReportChatTabularData(
      GetReportChatTabularDataParams(
        agentId: agentId,
        mainSuperAdminId: mainSuperAdminId,
        start: start,
        end: end,
        source: source,
        type: type,
        cursor: cursor,
        limit: limit,
      ),
    );

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (data) {
        _tabularData = data;
        _setInitialLoading(false);
      },
    );
  }

  Future<void> loadGraphicalData({
    required String agentId,
    required int mainSuperAdminId,
    String? start,
    String? end,
    String? type,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final result = await getReportChatCountsPerPageGraphicalData(
      GetReportChatCountsPerPageGraphicalDataParams(
        agentId: agentId,
        mainSuperAdminId: mainSuperAdminId,
        start: start,
        end: end,
        type: type,
      ),
    );

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (data) {
        _graphicalData = data;
        _setInitialLoading(false);
      },
    );
  }

  void _setInitialLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  String _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return failure.message;
    } else if (failure is NetworkFailure) {
      return 'No internet connection';
    } else {
      return 'An unexpected error occurred';
    }
  }
}
