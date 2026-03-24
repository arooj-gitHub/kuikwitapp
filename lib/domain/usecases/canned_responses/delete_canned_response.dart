import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/canned_responses_repository.dart';

class DeleteCannedResponse implements UseCase<bool, DeleteCannedResponseParams> {
  final CannedResponsesRepository repository;

  DeleteCannedResponse(this.repository);

  @override
  Future<Either<Failure, bool>> call(DeleteCannedResponseParams params) async {
    return await repository.deleteCannedResponse(params);
  }
}
