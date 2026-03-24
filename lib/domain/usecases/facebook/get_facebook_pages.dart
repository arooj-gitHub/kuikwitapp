import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/facebook_page.dart';
import '../../repositories/facebook_repository.dart';

class GetFacebookPages implements UseCase<List<FacebookPage>, NoParams> {
  final FacebookRepository repository;

  GetFacebookPages(this.repository);

  @override
  Future<Either<Failure, List<FacebookPage>>> call(NoParams params) async {
    // We first need to get the access token to fetch the pages
    final tokenResult = await repository.getFacebookAccessToken();

    return await tokenResult.fold(
          (failure) async => Left(failure),
          (accessToken) async {
        if (accessToken == null || accessToken.isEmpty) {
          return const Left(AuthFailure('No Facebook access token found'));
        }
        // Use the token to get the pages
        return await repository.getFacebookPages(accessToken);
      },
    );
  }
}
