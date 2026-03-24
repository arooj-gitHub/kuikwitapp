import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/label.dart';

class GetLabelsParams {
  final int mainSuperAdminId;
  final String agentId;
  final String type;
  final String? search;

  const GetLabelsParams({
    required this.mainSuperAdminId,
    required this.agentId,
    required this.type,
    this.search,
  });
}

class AddLabelParams {
  final int mainSuperAdminId;
  final String agentId;
  final String type;
  final String label;
  final String author;

  const AddLabelParams({
    required this.mainSuperAdminId,
    required this.agentId,
    required this.type,
    required this.label,
    required this.author,
  });
}

abstract class LabelsRepository {
  Future<Either<Failure, List<Label>>> getLabels(GetLabelsParams params);
  Future<Either<Failure, bool>> addLabel(AddLabelParams params);
  Future<Either<Failure, bool>> updateLabel({required String labelId, required String label});
  Future<Either<Failure, bool>> removeLabel({required String labelId});
}
