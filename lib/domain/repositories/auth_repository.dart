import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> signIn(String email, String password);
  Future<Either<Failure, User>> signUp(String email, String password, String name);
  Future<Either<Failure, bool>> signOut();
  Future<Either<Failure, bool>> checkLoginStatus();
  Future<Either<Failure, User?>> getCurrentUser();
  Future<Either<Failure, bool>> resetPassword(String email);
  Future<Either<Failure, bool>> confirmEmail(String email, String code);

  // Social Login
  Future<Either<Failure, User>> loginWithGoogle();
  Future<Either<Failure, User>> loginWithFacebook();
  Future<Either<Failure, User>> loginWithInstagram();
}
