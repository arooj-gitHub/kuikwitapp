import 'package:flutter/material.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/chat_count.dart';
import '../../domain/entities/dashboard_user.dart';
import '../../domain/entities/chat_count_per_page_per_day.dart';
import '../../domain/usecases/dashboard/get_user_active_chat_count.dart';
import '../../domain/usecases/dashboard/get_user_sales_done_count.dart';
import '../../domain/usecases/dashboard/get_user_closed_chats.dart';
import '../../domain/usecases/dashboard/get_user_total_chat_count.dart';
import '../../domain/usecases/dashboard/get_dashboard_users.dart';
import '../../domain/usecases/dashboard/get_chat_count_per_page_per_day.dart';
import '../../domain/usecases/dashboard/get_user_pending_chats_data.dart';
import '../../domain/entities/pending_chats.dart';

class DashboardProvider extends ChangeNotifier {
  final GetUserActiveChatCount getUserActiveChatCount;
  final GetUserSalesDoneCount getUserSalesDoneCount;
  final GetUserClosedChats getUserClosedChats;
  final GetUserTotalChatCount getUserTotalChatCount;
  final GetDashboardUsers getDashboardUsers;
  final GetChatCountPerPagePerDay getChatCountPerPagePerDay;
  final GetUserPendingChatsData getUserPendingChatsData;

  DashboardProvider({
    required this.getUserActiveChatCount,
    required this.getUserSalesDoneCount,
    required this.getUserClosedChats,
    required this.getUserTotalChatCount,
    required this.getDashboardUsers,
    required this.getChatCountPerPagePerDay,
    required this.getUserPendingChatsData,
  });

  ChatCount? _activeChatCount;
  ChatCount? _salesDoneCount;
  ChatCount? _closedChats;
  ChatCount? _totalChatCount;
  DashboardUsersList? _dashboardUsers;
  List<ChatCountPerPagePerDay> _chatCountPerPagePerDay = [];
  PendingChats? _pendingChats;
  
  bool _isLoading = false;
  String? _error;
  String _selectedTimeFrame = 'today';

  ChatCount? get activeChatCount => _activeChatCount;
  ChatCount? get salesDoneCount => _salesDoneCount;
  ChatCount? get closedChats => _closedChats;
  ChatCount? get totalChatCount => _totalChatCount;
  DashboardUsersList? get dashboardUsers => _dashboardUsers;
  List<ChatCountPerPagePerDay> get chatCountPerPagePerDay => _chatCountPerPagePerDay;
  PendingChats? get pendingChats => _pendingChats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedTimeFrame => _selectedTimeFrame;

  void setTimeFrame(String timeFrame) {
    _selectedTimeFrame = timeFrame;
    notifyListeners();
  }

  Future<void> loadDashboardData({
    required List<int> agentId,
    String? timeFrame,
    String? chartTimeFrame,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final effectiveTimeFrame = timeFrame ?? _selectedTimeFrame;
    final effectiveChartTimeFrame = chartTimeFrame ?? 'week';

    // Load all metrics in parallel
    await Future.wait([
      _loadActiveChatCount(agentId, effectiveTimeFrame),
      _loadSalesDoneCount(agentId, effectiveTimeFrame),
      _loadClosedChats(agentId, effectiveTimeFrame),
      _loadTotalChatCount(agentId, effectiveTimeFrame),
      _loadChatCountPerPagePerDay(agentId, effectiveChartTimeFrame),
      if (agentId.isNotEmpty) _loadPendingChatsData(agentId.first),
    ]);

    _setInitialLoading(false);
  }

  Future<void> _loadActiveChatCount(List<int> agentId, String timeFrame) async {
    final result = await getUserActiveChatCount(
      GetUserActiveChatCountParams(
        agentId: agentId,
        timeFrame: timeFrame,
      ),
    );

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
      },
      (count) {
        _activeChatCount = count;
        notifyListeners();
      },
    );
  }

  Future<void> _loadSalesDoneCount(List<int> agentId, String timeFrame) async {
    final result = await getUserSalesDoneCount(
      GetUserSalesDoneCountParams(
        agentId: agentId,
        timeFrame: timeFrame,
      ),
    );

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
      },
      (count) {
        _salesDoneCount = count;
        notifyListeners();
      },
    );
  }

  Future<void> _loadClosedChats(List<int> agentId, String timeFrame) async {
    final result = await getUserClosedChats(
      GetUserClosedChatsParams(
        agentId: agentId,
        timeFrame: timeFrame,
      ),
    );

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
      },
      (count) {
        _closedChats = count;
        notifyListeners();
      },
    );
  }

  Future<void> _loadTotalChatCount(List<int> agentId, String timeFrame) async {
    final result = await getUserTotalChatCount(
      GetUserTotalChatCountParams(
        agentId: agentId,
        timeFrame: timeFrame,
      ),
    );

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
      },
      (count) {
        _totalChatCount = count;
        notifyListeners();
      },
    );
  }

  // Individual metric loading methods for dropdown filters
  Future<void> loadSalesDoneCount({
    required List<int> agentId,
    required String timeFrame,
  }) async {
    await _loadSalesDoneCount(agentId, timeFrame);
  }

  Future<void> loadActiveChatCount({
    required List<int> agentId,
    required String timeFrame,
  }) async {
    await _loadActiveChatCount(agentId, timeFrame);
  }

  Future<void> loadClosedChats({
    required List<int> agentId,
    required String timeFrame,
  }) async {
    await _loadClosedChats(agentId, timeFrame);
  }

  Future<void> loadTotalChatCount({
    required List<int> agentId,
    required String timeFrame,
  }) async {
    await _loadTotalChatCount(agentId, timeFrame);
  }

  Future<void> loadChatCountPerPagePerDay({
    required List<int> agentId,
    required String source,
    String? timeFrame,
  }) async {
    await _loadChatCountPerPagePerDay(agentId, timeFrame ?? _selectedTimeFrame);
  }

  Future<void> loadDashboardUsers({
    String? paneltype,
    int? mainSuperAdminId,
    int? agentId,
    String? query,
    int? subscriptionAgentId,
    int? cursor,
    int? limit,
  }) async {
    _setInitialLoading(true);
    _clearError();

    final result = await getDashboardUsers(
      GetDashboardUsersParams(
        paneltype: paneltype,
        mainSuperAdminId: mainSuperAdminId,
        agentId: agentId,
        query: query,
        subscriptionAgentId: subscriptionAgentId,
        cursor: cursor,
        limit: limit,
      ),
    );

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
        _setInitialLoading(false);
      },
      (usersList) {
        _dashboardUsers = usersList;
        _setInitialLoading(false);
      },
    );
  }

  Future<void> _loadChatCountPerPagePerDay(List<int> agentId, String timeFrame) async {
    final result = await getChatCountPerPagePerDay(
      GetChatCountPerPagePerDayParams(
        agentId: agentId,
        source: 'all',
        timeFrame: timeFrame,
      ),
    );

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
      },
      (counts) {
        _chatCountPerPagePerDay = counts;
        notifyListeners();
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

  Future<void> _loadPendingChatsData(int agentId) async {
    final result = await getUserPendingChatsData(
      GetUserPendingChatsDataParams(
        agentId: agentId,
      ),
    );

    result.fold(
      (failure) {
        _setError(_mapFailureToMessage(failure));
      },
      (pendingChats) {
        _pendingChats = pendingChats;
        notifyListeners();
      },
    );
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
