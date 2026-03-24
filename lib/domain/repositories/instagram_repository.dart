import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/instagram_page.dart';

abstract class InstagramRepository {
  Future<Either<Failure, List<InstagramPage>>> getInstagramAccounts();
  Future<Either<Failure, List<InstagramPage>>> getInstagramAccountsWithToken(String token);
  Future<Either<Failure, String>> authenticate();
  Future<Either<Failure, bool>> connectInstagramAccount(String accountId);
  Future<Either<Failure, bool>> disconnectInstagramAccount(String accountId);
  Future<Either<Failure, bool>> toggleAccountChatAcceptance(String accountId, bool accept);
  Future<Either<Failure, String>> exchangeInstagramToken(String shortLivedToken);
  Future<Either<Failure, String>> getInstagramAuthUrl();
  Future<Either<Failure, bool>> handleInstagramCallback(String code);
  Future<Either<Failure, List<InstagramPage>>> getAllAccounts(String mainSuperAdminId, String source, {bool? onlySelected});
  Future<Either<Failure, bool>> addAccounts(List<Map<String, dynamic>> accounts);
  Future<Either<Failure, bool>> connectAccount(String accountId);
  Future<Either<Failure, bool>> disconnectAccount(String accountId);
  Future<Either<Failure, bool>> deleteAccount(String accountId);
  Future<Either<Failure, String?>> getInstagramAccessToken();
  Future<Either<Failure, void>> saveInstagramAccessToken(String token);
  Future<Either<Failure, String?>> getCurrentAccessToken();
  Future<Either<Failure, Map<String, dynamic>>> getUserProfile(String accessToken);
  Future<Either<Failure, Map<String, dynamic>>> checkOAuthStatus(String accessToken);
  Future<Either<Failure, Map<String, dynamic>>> getAccountAccessToken(String accountId, String userAccessToken);
  Future<Either<Failure, void>> clearInstagramData();
  Future<Either<Failure, void>> revokeInstagramAccess();
}
