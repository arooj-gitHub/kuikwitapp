import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/chat_count.dart';
import '../../repositories/dashboard_repository.dart';

class GetUserActiveChatCountParams {
  final List<int> agentId;
  final String? timeFrame;

  const GetUserActiveChatCountParams({
    required this.agentId,
    this.timeFrame,
  });
}

class GetUserActiveChatCount implements UseCase<ChatCount, GetUserActiveChatCountParams> {
  final DashboardRepository repository;

  GetUserActiveChatCount(this.repository);

  @override
  Future<Either<Failure, ChatCount>> call(GetUserActiveChatCountParams params) async {
    return await repository.getUserActiveChatCount(
      agentId: params.agentId,
      timeFrame: params.timeFrame,
    );
  }
}
