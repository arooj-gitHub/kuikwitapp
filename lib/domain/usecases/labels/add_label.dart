import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/labels_repository.dart';

class AddLabel implements UseCase<bool, AddLabelParams> {
  final LabelsRepository repository;

  AddLabel(this.repository);

  @override
  Future<Either<Failure, bool>> call(AddLabelParams params) async {
    return await repository.addLabel(params);
  }
}
