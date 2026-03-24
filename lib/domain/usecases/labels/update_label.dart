import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/labels_repository.dart';

class UpdateLabelParams {
  final String labelId;
  final String label;

  const UpdateLabelParams({required this.labelId, required this.label});
}

class UpdateLabel implements UseCase<bool, UpdateLabelParams> {
  final LabelsRepository repository;

  UpdateLabel(this.repository);

  @override
  Future<Either<Failure, bool>> call(UpdateLabelParams params) async {
    return await repository.updateLabel(labelId: params.labelId, label: params.label);
  }
}
