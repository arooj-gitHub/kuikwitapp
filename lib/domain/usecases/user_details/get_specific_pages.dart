import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/user_details_repository.dart';

class GetSpecificPages implements UseCase<List<Map<String, dynamic>>, GetSpecificPagesParams> {
  final UserDetailsRepository repository;

  GetSpecificPages(this.repository);

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> call(GetSpecificPagesParams params) async {
    return await repository.getSpecificPages(params);
  }
}
