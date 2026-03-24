import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/subscription_repository.dart';

class RemovePaymentMethod implements UseCase<bool, RemovePaymentMethodParams> {
  final SubscriptionRepository repository;

  RemovePaymentMethod(this.repository);

  @override
  Future<Either<Failure, bool>> call(RemovePaymentMethodParams params) async {
    return await repository.removePaymentMethodForCustomer(
      paymentMethodId: params.paymentMethodId,
    );
  }
}

class RemovePaymentMethodParams extends Equatable {
  final String paymentMethodId;

  const RemovePaymentMethodParams({
    required this.paymentMethodId,
  });

  @override
  List<Object?> get props => [paymentMethodId];
}
