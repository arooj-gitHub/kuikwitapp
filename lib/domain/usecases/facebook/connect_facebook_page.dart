import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/facebook_repository.dart';

class ConnectFacebookPage implements UseCase<bool, String> {
  final FacebookRepository repository;

  ConnectFacebookPage(this.repository);

  @override
  Future<Either<Failure, bool>> call(String pageId) async {
    return await repository.connectFacebookPage(pageId);
  }
}
