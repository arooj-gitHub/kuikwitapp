import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/report_graphical_data.dart';
import '../../repositories/report_repository.dart';

class GetReportChatCountsPerPageGraphicalDataParams {
  final String agentId;
  final int mainSuperAdminId;
  final String? start;
  final String? end;
  final String? type;

  const GetReportChatCountsPerPageGraphicalDataParams({
    required this.agentId,
    required this.mainSuperAdminId,
    this.start,
    this.end,
    this.type,
  });
}

class GetReportChatCountsPerPageGraphicalData implements UseCase<List<ReportGraphicalData>, GetReportChatCountsPerPageGraphicalDataParams> {
  final ReportRepository repository;

  GetReportChatCountsPerPageGraphicalData(this.repository);

  @override
  Future<Either<Failure, List<ReportGraphicalData>>> call(GetReportChatCountsPerPageGraphicalDataParams params) async {
    return await repository.getReportChatCountsPerPageGraphicalData(
      agentId: params.agentId,
      mainSuperAdminId: params.mainSuperAdminId,
      start: params.start,
      end: params.end,
      type: params.type,
    );
  }
}
