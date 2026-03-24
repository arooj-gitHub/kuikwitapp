import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/chat_count.dart';
import '../../domain/entities/dashboard_user.dart';
import '../../domain/entities/chat_count_per_page_per_day.dart';
import '../../domain/entities/pending_chats.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource remoteDataSource;

  DashboardRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ChatCount>> getUserActiveChatCount({
    required List<int> agentId,
    String? timeFrame,
  }) async {
    try {
      final result = await remoteDataSource.getUserActiveChatCount(
        agentId: agentId,
        timeFrame: timeFrame,
      );
      return Right(result);
    } on ServerFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatCount>> getUserSalesDoneCount({
    required List<int> agentId,
    String? timeFrame,
  }) async {
    try {
      final result = await remoteDataSource.getUserSalesDoneCount(
        agentId: agentId,
        timeFrame: timeFrame,
      );
      return Right(result);
    } on ServerFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatCount>> getUserClosedChats({
    required List<int> agentId,
    String? timeFrame,
  }) async {
    try {
      final result = await remoteDataSource.getUserClosedChats(
        agentId: agentId,
        timeFrame: timeFrame,
      );
      return Right(result);
    } on ServerFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatCount>> getUserTotalChatCount({
    required List<int> agentId,
    String? timeFrame,
  }) async {
    try {
      final result = await remoteDataSource.getUserTotalChatCount(
        agentId: agentId,
        timeFrame: timeFrame,
      );
      return Right(result);
    } on ServerFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, DashboardUsersList>> getDashboardUsers({
    String? paneltype,
    int? mainSuperAdminId,
    int? agentId,
    String? query,
    int? subscriptionAgentId,
    int? cursor,
    int? limit,
  }) async {
    try {
      final result = await remoteDataSource.getDashboardUsers(
        paneltype: paneltype,
        mainSuperAdminId: mainSuperAdminId,
        agentId: agentId,
        query: query,
        subscriptionAgentId: subscriptionAgentId,
        cursor: cursor,
        limit: limit,
      );
      return Right(result);
    } on ServerFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ChatCountPerPagePerDay>>> getChatCountPerPagePerDay({
    required List<int> agentId,
    required String source,
    String? timeFrame,
  }) async {
    try {
      final result = await remoteDataSource.getChatCountPerPagePerDay(
        agentId: agentId,
        source: source,
        timeFrame: timeFrame,
      );
      return Right(result);
    } on ServerFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PendingChats>> getUserPendingChatsData({
    required int agentId,
  }) async {
    try {
      final result = await remoteDataSource.getUserPendingChatsData(
        agentId: agentId,
      );
      return Right(result);
    } on ServerFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
