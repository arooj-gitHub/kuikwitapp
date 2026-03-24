import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/chat_count.dart';
import '../entities/dashboard_user.dart';
import '../entities/chat_count_per_page_per_day.dart';
import '../entities/pending_chats.dart';

abstract class DashboardRepository {
  Future<Either<Failure, ChatCount>> getUserActiveChatCount({
    required List<int> agentId,
    String? timeFrame,
  });

  Future<Either<Failure, ChatCount>> getUserSalesDoneCount({
    required List<int> agentId,
    String? timeFrame,
  });

  Future<Either<Failure, ChatCount>> getUserClosedChats({
    required List<int> agentId,
    String? timeFrame,
  });

  Future<Either<Failure, ChatCount>> getUserTotalChatCount({
    required List<int> agentId,
    String? timeFrame,
  });

  Future<Either<Failure, DashboardUsersList>> getDashboardUsers({
    String? paneltype,
    int? mainSuperAdminId,
    int? agentId,
    String? query,
    int? subscriptionAgentId,
    int? cursor,
    int? limit,
  });

  Future<Either<Failure, List<ChatCountPerPagePerDay>>> getChatCountPerPagePerDay({
    required List<int> agentId,
    required String source,
    String? timeFrame,
  });

  Future<Either<Failure, PendingChats>> getUserPendingChatsData({
    required int agentId,
  });
}
