import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/chat_count_per_page_per_day.dart';
import '../../repositories/dashboard_repository.dart';

class GetChatCountPerPagePerDayParams {
  final List<int> agentId;
  final String source;
  final String? timeFrame;

  const GetChatCountPerPagePerDayParams({
    required this.agentId,
    required this.source,
    this.timeFrame,
  });
}

class GetChatCountPerPagePerDay implements UseCase<List<ChatCountPerPagePerDay>, GetChatCountPerPagePerDayParams> {
  final DashboardRepository repository;

  GetChatCountPerPagePerDay(this.repository);

  @override
  Future<Either<Failure, List<ChatCountPerPagePerDay>>> call(GetChatCountPerPagePerDayParams params) async {
    return await repository.getChatCountPerPagePerDay(
      agentId: params.agentId,
      source: params.source,
      timeFrame: params.timeFrame,
    );
  }
}
