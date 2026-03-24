import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/canned_response.dart';
import '../../domain/repositories/canned_responses_repository.dart';
import '../datasources/canned_responses_remote_datasource.dart';

class CannedResponsesRepositoryImpl implements CannedResponsesRepository {
  final CannedResponsesRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  CannedResponsesRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<CannedResponse>>> getCannedResponses(
    GetCannedResponsesParams params,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final responses = await remoteDataSource.getCannedResponses(params);
        return Right(responses);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get canned responses: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> addCannedResponse(
    AddCannedResponseParams params,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final success = await remoteDataSource.addCannedResponse(params);
        return Right(success);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to add canned response: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> updateCannedResponse(
    UpdateCannedResponseParams params,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final success = await remoteDataSource.updateCannedResponse(params);
        return Right(success);
      } catch (e) {
        if (e is ServerFailure) return Left(e);
        return Left(ServerFailure('Failed to update canned response: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteCannedResponse(
    DeleteCannedResponseParams params,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final success = await remoteDataSource.deleteCannedResponse(params);
        return Right(success);
      } catch (e) {
        if (e is ServerFailure) return Left(e);
        return Left(ServerFailure('Failed to delete canned response: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}
