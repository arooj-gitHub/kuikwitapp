import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/instagram_repository.dart';

class AuthenticateWithInstagram implements UseCase<String, NoParams> {
  final InstagramRepository repository;

  AuthenticateWithInstagram(this.repository);

  @override
  Future<Either<Failure, String>> call(NoParams params) async {
  // Correct: Call the repository, which calls the data source
  return await repository.authenticate();
  }
}
