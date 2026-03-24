import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/chat_count.dart';
import '../../repositories/dashboard_repository.dart';

class GetUserTotalChatCountParams {
  final List<int> agentId;
  final String? timeFrame;

  const GetUserTotalChatCountParams({
    required this.agentId,
    this.timeFrame,
  });
}

class GetUserTotalChatCount implements UseCase<ChatCount, GetUserTotalChatCountParams> {
  final DashboardRepository repository;

  GetUserTotalChatCount(this.repository);

  @override
  Future<Either<Failure, ChatCount>> call(GetUserTotalChatCountParams params) async {
    return await repository.getUserTotalChatCount(
      agentId: params.agentId,
      timeFrame: params.timeFrame,
    );
  }
}
