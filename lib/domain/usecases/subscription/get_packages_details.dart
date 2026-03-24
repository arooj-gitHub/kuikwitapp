import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/package.dart';
import '../../repositories/subscription_repository.dart';

class GetPackagesDetails implements UseCase<List<Package>, NoParams> {
  final SubscriptionRepository repository;

  GetPackagesDetails(this.repository);

  @override
  Future<Either<Failure, List<Package>>> call(NoParams params) async {
    return await repository.getPackagesDetails();
  }
}
