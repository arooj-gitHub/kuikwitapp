import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/twilio_configuration.dart';
import '../../repositories/twilio_repository.dart';

class GetTwilioConfiguration implements UseCase<TwilioConfiguration, NoParams> {
  final TwilioRepository repository;

  GetTwilioConfiguration(this.repository);

  @override
  Future<Either<Failure, TwilioConfiguration>> call(NoParams params) async {
    return await repository.getTwilioConfiguration();
  }
}
