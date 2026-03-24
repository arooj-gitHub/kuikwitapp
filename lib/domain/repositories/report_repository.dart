import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/report_tabular_data.dart';
import '../entities/report_graphical_data.dart';

abstract class ReportRepository {
  Future<Either<Failure, ReportTabularDataList>> getReportChatTabularData({
    required String agentId,
    required int mainSuperAdminId,
    required String start,
    required String end,
    required String source,
    String? type,
    int? cursor,
    required int limit,
  });

  Future<Either<Failure, List<ReportGraphicalData>>> getReportChatCountsPerPageGraphicalData({
    required String agentId,
    required int mainSuperAdminId,
    String? start,
    String? end,
    String? type,
  });
}
