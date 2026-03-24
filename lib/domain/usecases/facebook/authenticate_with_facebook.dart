import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/facebook_repository.dart';

class AuthenticateWithFacebook implements UseCase<String, NoParams> {
  final FacebookRepository repository;

  AuthenticateWithFacebook(this.repository);

  @override
  Future<Either<Failure, String>> call(NoParams params) async {
    return await repository.authenticateWithFacebook();
  }
}
