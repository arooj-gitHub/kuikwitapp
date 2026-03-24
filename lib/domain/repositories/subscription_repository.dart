import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/package.dart';
import '../entities/current_subscription.dart';

abstract class SubscriptionRepository {
  Future<Either<Failure, List<Package>>> getPackagesDetails();
  Future<Either<Failure, CurrentSubscriptionData>> getCurrentSubscriptions({
    required String subscriptionId,
    required String stripeCustomerId,
  });
  Future<Either<Failure, bool>> addPaymentMethodForCustomer({
    required String stripeCustomerId,
    required String paymentMethodId,
  });
  Future<Either<Failure, bool>> removePaymentMethodForCustomer({
    required String paymentMethodId,
  });
}
