import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/repositories/user_details_repository.dart';
import '../datasources/user_details_remote_datasource.dart';

class UserDetailsRepositoryImpl implements UserDetailsRepository {
  final UserDetailsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  UserDetailsRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getSpecificPages(
    GetSpecificPagesParams params,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final pages = await remoteDataSource.getSpecificPages(params.idArray);
        return Right(pages);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get specific pages: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllPages(
    GetAllPagesParams params,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final pages = await remoteDataSource.getAllPages(
          mainSuperAdminId: params.mainSuperAdminId,
          source: params.source,
          onlySelected: params.onlySelected,
        );
        return Right(pages);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get all pages: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> updateUser(
    UpdateUserParams params,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.updateUser(
          id: params.id,
          username: params.username,
          pseudonym: params.pseudonym,
          picture: params.picture,
          number: params.number,
          status: params.status,
          agentlimitchatassign: params.agentlimitchatassign,
          agentcommentlimit: params.agentcommentlimit,
          pages: params.pages,
          commentPages: params.commentPages,
          plans: params.plans,
          mainSuperAdminId: params.mainSuperAdminId,
        );
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to update user: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}
