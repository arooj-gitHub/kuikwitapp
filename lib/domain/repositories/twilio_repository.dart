import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/twilio_configuration.dart';

abstract class TwilioRepository {
  Future<Either<Failure, TwilioConfiguration>> getTwilioConfiguration();
  Future<Either<Failure, bool>> addTwilioConfiguration(String accountSID, String authToken);
  Future<Either<Failure, bool>> disconnectTwilioConfiguration(String accountSID, String authToken);
  Future<Either<Failure, bool>> addTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber);
  Future<Either<Failure, bool>> connectTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber);
  Future<Either<Failure, bool>> disconnectTwilioPhoneNumber(String accountSID, String authToken, String phoneNumber);
}
