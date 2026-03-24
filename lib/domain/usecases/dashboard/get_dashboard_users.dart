import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/dashboard_user.dart';
import '../../repositories/dashboard_repository.dart';

class GetDashboardUsersParams {
  final String? paneltype;
  final int? mainSuperAdminId;
  final int? agentId;
  final String? query;
  final int? subscriptionAgentId;
  final int? cursor;
  final int? limit;

  const GetDashboardUsersParams({
    this.paneltype,
    this.mainSuperAdminId,
    this.agentId,
    this.query,
    this.subscriptionAgentId,
    this.cursor,
    this.limit,
  });
}

class GetDashboardUsers implements UseCase<DashboardUsersList, GetDashboardUsersParams> {
  final DashboardRepository repository;

  GetDashboardUsers(this.repository);

  @override
  Future<Either<Failure, DashboardUsersList>> call(GetDashboardUsersParams params) async {
    return await repository.getDashboardUsers(
      paneltype: params.paneltype,
      mainSuperAdminId: params.mainSuperAdminId,
      agentId: params.agentId,
      query: params.query,
      subscriptionAgentId: params.subscriptionAgentId,
      cursor: params.cursor,
      limit: params.limit,
    );
  }
}
