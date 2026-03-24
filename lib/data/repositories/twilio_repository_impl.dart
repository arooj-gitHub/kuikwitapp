import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/twilio_configuration.dart';
import '../../domain/repositories/twilio_repository.dart';
import '../datasources/twilio_remote_datasource.dart';

class TwilioRepositoryImpl implements TwilioRepository {
  final TwilioRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  TwilioRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, TwilioConfiguration>> getTwilioConfiguration() async {
    if (await networkInfo.isConnected) {
      try {
        final configuration = await remoteDataSource.getTwilioConfiguration();
        return Right(configuration);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get Twilio configuration: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> addTwilioConfiguration(String accountSID, String authToken) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.addTwilioConfiguration(accountSID, authToken);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to add Twilio configuration: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> disconnectTwilioConfiguration(String accountSID, String authToken) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.disconnectTwilioConfiguration(accountSID, authToken);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to disconnect Twilio configuration: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> addTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.addTwilioPhoneNumber(accountSID, authToken, phoneNumber);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to add Twilio phone number: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> connectTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.connectTwilioPhoneNumber(accountSID, authToken, phoneNumber);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to connect Twilio phone number: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> disconnectTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.disconnectTwilioPhoneNumber(accountSID, authToken, phoneNumber);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to disconnect Twilio phone number: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}
