import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/current_subscription.dart';
import '../../repositories/subscription_repository.dart';

class GetCurrentSubscription implements UseCase<CurrentSubscriptionData, GetCurrentSubscriptionParams> {
  final SubscriptionRepository repository;

  GetCurrentSubscription(this.repository);

  @override
  Future<Either<Failure, CurrentSubscriptionData>> call(GetCurrentSubscriptionParams params) async {
    return await repository.getCurrentSubscriptions(
      subscriptionId: params.subscriptionId,
      stripeCustomerId: params.stripeCustomerId,
    );
  }
}

class GetCurrentSubscriptionParams extends Equatable {
  final String subscriptionId;
  final String stripeCustomerId;

  const GetCurrentSubscriptionParams({
    required this.subscriptionId,
    required this.stripeCustomerId,
  });

  @override
  List<Object?> get props => [subscriptionId, stripeCustomerId];
}
