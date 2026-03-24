import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/report_tabular_data.dart';
import '../../repositories/report_repository.dart';

class GetReportChatTabularDataParams {
  final String agentId;
  final int mainSuperAdminId;
  final String start;
  final String end;
  final String source;
  final String? type;
  final int? cursor;
  final int limit;

  const GetReportChatTabularDataParams({
    required this.agentId,
    required this.mainSuperAdminId,
    required this.start,
    required this.end,
    required this.source,
    this.type,
    this.cursor,
    required this.limit,
  });
}

class GetReportChatTabularData implements UseCase<ReportTabularDataList, GetReportChatTabularDataParams> {
  final ReportRepository repository;

  GetReportChatTabularData(this.repository);

  @override
  Future<Either<Failure, ReportTabularDataList>> call(GetReportChatTabularDataParams params) async {
    return await repository.getReportChatTabularData(
      agentId: params.agentId,
      mainSuperAdminId: params.mainSuperAdminId,
      start: params.start,
      end: params.end,
      source: params.source,
      type: params.type,
      cursor: params.cursor,
      limit: params.limit,
    );
  }
}
