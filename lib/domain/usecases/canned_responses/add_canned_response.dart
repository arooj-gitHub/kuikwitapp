import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/canned_responses_repository.dart';

class AddCannedResponse implements UseCase<bool, AddCannedResponseParams> {
  final CannedResponsesRepository repository;

  AddCannedResponse(this.repository);

  @override
  Future<Either<Failure, bool>> call(AddCannedResponseParams params) async {
    return await repository.addCannedResponse(params);
  }
}
