import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/label.dart';
import '../../domain/repositories/labels_repository.dart';
import '../datasources/labels_remote_datasource.dart';

class LabelsRepositoryImpl implements LabelsRepository {
  final LabelsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  LabelsRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Label>>> getLabels(GetLabelsParams params) async {
    if (await networkInfo.isConnected) {
      try {
        final labels = await remoteDataSource.getLabels(params);
        return Right(labels);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get labels: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> addLabel(AddLabelParams params) async {
    if (await networkInfo.isConnected) {
      try {
        final success = await remoteDataSource.addLabel(params);
        return Right(success);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to add label: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> updateLabel({required String labelId, required String label}) async {
    if (await networkInfo.isConnected) {
      try {
        final success = await remoteDataSource.updateLabel(labelId: labelId, label: label);
        return Right(success);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to update label: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> removeLabel({required String labelId}) async {
    if (await networkInfo.isConnected) {
      try {
        final success = await remoteDataSource.removeLabel(labelId: labelId);
        return Right(success);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to remove label: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}
