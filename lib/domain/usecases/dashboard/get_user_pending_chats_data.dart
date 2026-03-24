import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/pending_chats.dart';
import '../../repositories/dashboard_repository.dart';

class GetUserPendingChatsData implements UseCase<PendingChats, GetUserPendingChatsDataParams> {
  final DashboardRepository repository;

  GetUserPendingChatsData(this.repository);

  @override
  Future<Either<Failure, PendingChats>> call(GetUserPendingChatsDataParams params) async {
    return await repository.getUserPendingChatsData(
      agentId: params.agentId,
    );
  }
}

class GetUserPendingChatsDataParams {
  final int agentId;

  GetUserPendingChatsDataParams({
    required this.agentId,
  });
}

