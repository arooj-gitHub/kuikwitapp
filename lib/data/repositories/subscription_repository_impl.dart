import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/package.dart';
import '../../domain/entities/current_subscription.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../datasources/subscription_remote_datasource.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  SubscriptionRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Package>>> getPackagesDetails() async {
    if (await networkInfo.isConnected) {
      try {
        final packages = await remoteDataSource.getPackagesDetails();
        return Right(packages);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get packages: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, CurrentSubscriptionData>> getCurrentSubscriptions({
    required String subscriptionId,
    required String stripeCustomerId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final data = await remoteDataSource.getCurrentSubscriptions(
          subscriptionId: subscriptionId,
          stripeCustomerId: stripeCustomerId,
        );
        return Right(data);
      } catch (e) {
        if (e is ServerFailure) return Left(e);
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> addPaymentMethodForCustomer({
    required String stripeCustomerId,
    required String paymentMethodId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final success = await remoteDataSource.addPaymentMethodForCustomer(
          stripeCustomerId: stripeCustomerId,
          paymentMethodId: paymentMethodId,
        );
        return Right(success);
      } catch (e) {
        if (e is ServerFailure) return Left(e);
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> removePaymentMethodForCustomer({
    required String paymentMethodId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final success = await remoteDataSource.removePaymentMethodForCustomer(
          paymentMethodId: paymentMethodId,
        );
        return Right(success);
      } catch (e) {
        if (e is ServerFailure) return Left(e);
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}
