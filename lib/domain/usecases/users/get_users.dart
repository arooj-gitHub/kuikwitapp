import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/app_user.dart';
import '../../repositories/users_repository.dart';

class GetUsers implements UseCase<UsersList, GetUsersParams> {
  final UsersRepository repository;

  GetUsers(this.repository);

  @override
  Future<Either<Failure, UsersList>> call(GetUsersParams params) async {
    return await repository.getUsers(params);
  }
}
