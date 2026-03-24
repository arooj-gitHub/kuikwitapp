import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/chat_count.dart';
import '../../repositories/dashboard_repository.dart';

class GetUserSalesDoneCountParams {
  final List<int> agentId;
  final String? timeFrame;

  const GetUserSalesDoneCountParams({
    required this.agentId,
    this.timeFrame,
  });
}

class GetUserSalesDoneCount implements UseCase<ChatCount, GetUserSalesDoneCountParams> {
  final DashboardRepository repository;

  GetUserSalesDoneCount(this.repository);

  @override
  Future<Either<Failure, ChatCount>> call(GetUserSalesDoneCountParams params) async {
    return await repository.getUserSalesDoneCount(
      agentId: params.agentId,
      timeFrame: params.timeFrame,
    );
  }
}
