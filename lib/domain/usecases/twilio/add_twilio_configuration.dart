import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/twilio_repository.dart';

class AddTwilioConfigurationParams {
  final String accountSID;
  final String authToken;

  AddTwilioConfigurationParams({
    required this.accountSID,
    required this.authToken,
  });
}

class AddTwilioConfiguration implements UseCase<bool, AddTwilioConfigurationParams> {
  final TwilioRepository repository;

  AddTwilioConfiguration(this.repository);

  @override
  Future<Either<Failure, bool>> call(AddTwilioConfigurationParams params) async {
    return await repository.addTwilioConfiguration(params.accountSID, params.authToken);
  }
}
