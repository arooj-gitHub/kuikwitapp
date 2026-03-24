import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/instagram_repository.dart';

class ConnectInstagramAccount implements UseCase<bool, String> {
  final InstagramRepository repository;

  ConnectInstagramAccount(this.repository);

  @override
  Future<Either<Failure, bool>> call(String accountId) async {
    return await repository.connectInstagramAccount(accountId);
  }
}
