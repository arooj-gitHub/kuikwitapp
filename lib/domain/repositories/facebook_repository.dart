import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/facebook_page.dart';

abstract class FacebookRepository {
  Future<Either<Failure, List<FacebookPage>>> getFacebookPages(String accessToken);
  Future<Either<Failure, String>> getFacebookOAuthUrl();

  Future<Either<Failure, bool>> connectFacebookPage(String pageId);
  Future<Either<Failure, bool>> disconnectFacebookPage(String pageId);
  Future<Either<Failure, bool>> togglePageChatAcceptance(
      String pageId, bool accept);
  Future<Either<Failure, String>> authenticateWithFacebook();
  Future<Either<Failure, bool>> handleFacebookCallback(String code);
  Future<Either<Failure, List<FacebookPage>>> getAllPages(
      String mainSuperAdminId, String source,
      {bool? onlySelected});
  Future<Either<Failure, bool>> addPages(List<Map<String, dynamic>> pages);
  Future<Either<Failure, bool>> connectPage(String pageId);
  Future<Either<Failure, bool>> disconnectPage(String pageId);
  Future<Either<Failure, bool>> deletePage(String pageId);
  Future<Either<Failure, String?>> getFacebookAccessToken();
  Future<Either<Failure, void>> saveFacebookAccessToken(String token);
  Future<Either<Failure, void>> clearFacebookData();
  Future<Either<Failure, Map<String, dynamic>>> getUserProfile(
      String accessToken);
  Future<Either<Failure, Map<String, dynamic>>> checkOAuthStatus(
      String accessToken);
  Future<Either<Failure, Map<String, dynamic>>> getPageAccessToken(
      String pageId, String userAccessToken);
  Future<Either<Failure, String?>> getCurrentAccessToken();
  Future<Either<Failure, List<FacebookPage>>> getWhatsAppBusinessAccounts(
      String accessToken);
  Future<Either<Failure, Map<String, dynamic>>> getWabaDetails(
      String wabaId, String accessToken);
  Future<Either<Failure, Map<String, dynamic>>> getPhoneNumberDetails(
      String phoneNumberId, String accessToken);
  Future<Either<Failure, Map<String, dynamic>>> getWhatsAppBusinessProfile(
      String phoneNumberId, String accessToken);
  Future<Either<Failure, bool>> subscribeAppToWaba(
      String wabaId, String businessToken);
  Future<Either<Failure, bool>> registerPhoneNumber(
      String phoneNumberId, String businessToken, String pin);
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, Map<String, dynamic>>> exchangeFacebookToken(
      String shortLivedToken, String userId);
  Future<Either<Failure, Map<String, dynamic>>> subscribeFacebookPages(
      List<String> pageIds, List<String> accessTokens);
}
