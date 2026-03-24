import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/label.dart';
import '../../repositories/labels_repository.dart';

class GetLabels implements UseCase<List<Label>, GetLabelsParams> {
  final LabelsRepository repository;

  GetLabels(this.repository);

  @override
  Future<Either<Failure, List<Label>>> call(GetLabelsParams params) async {
    return await repository.getLabels(params);
  }
}
