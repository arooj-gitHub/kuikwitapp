import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/instagram_page.dart';
import '../../repositories/instagram_repository.dart';

class GetInstagramAccounts implements UseCase<List<InstagramPage>, NoParams> {
  final InstagramRepository repository;

  GetInstagramAccounts(this.repository);

  @override
  Future<Either<Failure, List<InstagramPage>>> call(NoParams params) async {
    return await repository.getInstagramAccounts();
  }
}
