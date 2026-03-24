import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/chat_count.dart';
import '../../repositories/dashboard_repository.dart';

class GetUserClosedChatsParams {
  final List<int> agentId;
  final String? timeFrame;

  const GetUserClosedChatsParams({
    required this.agentId,
    this.timeFrame,
  });
}

class GetUserClosedChats implements UseCase<ChatCount, GetUserClosedChatsParams> {
  final DashboardRepository repository;

  GetUserClosedChats(this.repository);

  @override
  Future<Either<Failure, ChatCount>> call(GetUserClosedChatsParams params) async {
    return await repository.getUserClosedChats(
      agentId: params.agentId,
      timeFrame: params.timeFrame,
    );
  }
}
