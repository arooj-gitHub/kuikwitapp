import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/users_repository.dart';
import '../datasources/users_remote_datasource.dart';

class UsersRepositoryImpl implements UsersRepository {
  final UsersRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  UsersRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, UsersList>> getUsers(GetUsersParams params) async {
    if (await networkInfo.isConnected) {
      try {
        final usersList = await remoteDataSource.getUsers(params);
        return Right(usersList);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get users: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}
