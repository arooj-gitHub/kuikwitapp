import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/user_details_repository.dart';

class UpdateUser implements UseCase<Map<String, dynamic>, UpdateUserParams> {
  final UserDetailsRepository repository;

  UpdateUser(this.repository);

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(UpdateUserParams params) async {
    return await repository.updateUser(params);
  }
}
