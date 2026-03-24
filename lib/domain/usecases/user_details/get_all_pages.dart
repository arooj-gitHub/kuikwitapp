import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/user_details_repository.dart';

class GetAllPages implements UseCase<List<Map<String, dynamic>>, GetAllPagesParams> {
  final UserDetailsRepository repository;

  GetAllPages(this.repository);

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> call(GetAllPagesParams params) async {
    return await repository.getAllPages(params);
  }
}
