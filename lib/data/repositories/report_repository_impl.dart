import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/report_tabular_data.dart';
import '../../domain/entities/report_graphical_data.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/report_remote_datasource.dart';

class ReportRepositoryImpl implements ReportRepository {
  final ReportRemoteDataSource remoteDataSource;

  ReportRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ReportTabularDataList>> getReportChatTabularData({
    required String agentId,
    required int mainSuperAdminId,
    required String start,
    required String end,
    required String source,
    String? type,
    int? cursor,
    required int limit,
  }) async {
    try {
      final result = await remoteDataSource.getReportChatTabularData(
        agentId: agentId,
        mainSuperAdminId: mainSuperAdminId,
        start: start,
        end: end,
        source: source,
        type: type,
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
  Future<Either<Failure, List<ReportGraphicalData>>> getReportChatCountsPerPageGraphicalData({
    required String agentId,
    required int mainSuperAdminId,
    String? start,
    String? end,
    String? type,
  }) async {
    try {
      final result = await remoteDataSource.getReportChatCountsPerPageGraphicalData(
        agentId: agentId,
        mainSuperAdminId: mainSuperAdminId,
        start: start,
        end: end,
        type: type,
      );
      return Right(result);
    } on ServerFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
