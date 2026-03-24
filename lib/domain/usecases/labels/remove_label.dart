import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/labels_repository.dart';

class RemoveLabel implements UseCase<bool, String> {
  final LabelsRepository repository;

  RemoveLabel(this.repository);

  @override
  Future<Either<Failure, bool>> call(String labelId) async {
    return await repository.removeLabel(labelId: labelId);
  }
}
