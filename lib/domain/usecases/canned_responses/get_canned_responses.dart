import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/canned_response.dart';
import '../../repositories/canned_responses_repository.dart';

class GetCannedResponses implements UseCase<List<CannedResponse>, GetCannedResponsesParams> {
  final CannedResponsesRepository repository;

  GetCannedResponses(this.repository);

  @override
  Future<Either<Failure, List<CannedResponse>>> call(GetCannedResponsesParams params) async {
    return await repository.getCannedResponses(params);
  }
}
