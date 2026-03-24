import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/app_user.dart';

class GetUsersParams {
  final int? cursor;
  final int? limit;
  final int? roleID;
  final String? query;
  final String panelType;
  final String mainSuperAdminId;
  final bool? needPage;
  final int? deletedUsersOnly;

  const GetUsersParams({
    this.cursor,
    this.limit,
    this.roleID,
    this.query,
    required this.panelType,
    required this.mainSuperAdminId,
    this.needPage,
    this.deletedUsersOnly,
  });
}

abstract class UsersRepository {
  Future<Either<Failure, UsersList>> getUsers(GetUsersParams params);
}
