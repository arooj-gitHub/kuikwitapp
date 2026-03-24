import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/canned_responses_repository.dart';

class UpdateCannedResponse implements UseCase<bool, UpdateCannedResponseParams> {
  final CannedResponsesRepository repository;

  UpdateCannedResponse(this.repository);

  @override
  Future<Either<Failure, bool>> call(UpdateCannedResponseParams params) async {
    return await repository.updateCannedResponse(params);
  }
}
