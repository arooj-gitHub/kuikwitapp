import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/subscription_repository.dart';

class AddPaymentMethod implements UseCase<bool, AddPaymentMethodParams> {
  final SubscriptionRepository repository;

  AddPaymentMethod(this.repository);

  @override
  Future<Either<Failure, bool>> call(AddPaymentMethodParams params) async {
    return await repository.addPaymentMethodForCustomer(
      stripeCustomerId: params.stripeCustomerId,
      paymentMethodId: params.paymentMethodId,
    );
  }
}

class AddPaymentMethodParams extends Equatable {
  final String stripeCustomerId;
  final String paymentMethodId;

  const AddPaymentMethodParams({
    required this.stripeCustomerId,
    required this.paymentMethodId,
  });

  @override
  List<Object?> get props => [stripeCustomerId, paymentMethodId];
}
