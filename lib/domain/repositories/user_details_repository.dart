import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';

class GetSpecificPagesParams {
  final List<String> idArray;

  const GetSpecificPagesParams({required this.idArray});
}

class GetAllPagesParams {
  final int mainSuperAdminId;
  final String source;
  final bool? onlySelected;

  const GetAllPagesParams({
    required this.mainSuperAdminId,
    required this.source,
    this.onlySelected,
  });
}

class UpdateUserParams {
  final String id;
  final String? username;
  final String? pseudonym;
  final String? picture;
  final String? number;
  final int? status;
  final int? agentlimitchatassign;
  final int? agentcommentlimit;
  final List<String>? pages;
  final List<String>? commentPages;
  final String? plans;
  final int? mainSuperAdminId;

  const UpdateUserParams({
    required this.id,
    this.username,
    this.pseudonym,
    this.picture,
    this.number,
    this.status,
    this.agentlimitchatassign,
    this.agentcommentlimit,
    this.pages,
    this.commentPages,
    this.plans,
    this.mainSuperAdminId,
  });
}

abstract class UserDetailsRepository {
  Future<Either<Failure, List<Map<String, dynamic>>>> getSpecificPages(
    GetSpecificPagesParams params,
  );
  
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllPages(
    GetAllPagesParams params,
  );
  
  Future<Either<Failure, Map<String, dynamic>>> updateUser(
    UpdateUserParams params,
  );
}
