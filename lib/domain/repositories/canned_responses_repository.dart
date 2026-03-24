import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/canned_response.dart';

class GetCannedResponsesParams {
  final String mainSuperAdminId;
  final String agentId;
  final String type;
  final String? search;

  const GetCannedResponsesParams({
    required this.mainSuperAdminId,
    required this.agentId,
    required this.type,
    this.search,
  });
}

class AddCannedResponseParams {
  final int mainSuperAdminId;
  final String agentId;
  final String type;
  final String short;
  final String long;

  const AddCannedResponseParams({
    required this.mainSuperAdminId,
    required this.agentId,
    required this.type,
    required this.short,
    required this.long,
  });
}

class UpdateCannedResponseParams {
  final String responseId;
  final String short;
  final String long;


  const UpdateCannedResponseParams({
    required this.responseId,
    required this.short,
    required this.long,

  });
}

class DeleteCannedResponseParams {
  final String id;

  const DeleteCannedResponseParams({
    required this.id,
  });
}

abstract class CannedResponsesRepository {
  Future<Either<Failure, List<CannedResponse>>> getCannedResponses(
    GetCannedResponsesParams params,
  );
  
  Future<Either<Failure, bool>> addCannedResponse(
    AddCannedResponseParams params,
  );

  Future<Either<Failure, bool>> updateCannedResponse(
    UpdateCannedResponseParams params,
  );

  Future<Either<Failure, bool>> deleteCannedResponse(
    DeleteCannedResponseParams params,
  );
}
