import 'package:dartz/dartz.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/facebook_page.dart';
import '../../domain/repositories/facebook_repository.dart';
import '../datasources/facebook_local_datasource.dart';
import '../datasources/facebook_remote_datasource.dart';
import '../models/facebook_page_model.dart';

class FacebookRepositoryImpl implements FacebookRepository {
  final FacebookRemoteDataSource remoteDataSource;
  final FacebookLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  FacebookRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  Future<Either<Failure, List<FacebookPage>>> getFacebookPages(String accessToken) async {
    if (await networkInfo.isConnected) {
      try {
        final accessToken = await localDataSource.getFacebookAccessToken();
        if (accessToken == null) {
          return const Left(AuthFailure('No Facebook access token found'));
        }

        // Step 1: Get pages from Facebook Graph API
        final remotePages = await remoteDataSource.getFacebookPages(accessToken);
        
        // Step 2: Get local pages
        final localPages = await localDataSource.getConnectedPages();
        
        // Step 3: Try to get connected pages from backend
        List<FacebookPageModel> backendPages = [];
        try {
          backendPages = await remoteDataSource.getConnectedPagesFromBackend();
        } catch (e) {
          // If backend call fails, continue with local data
          // Don't log sensitive error details
        }
        
        // Step 4: Merge Facebook pages with backend and local data
        final mergedPages = remotePages.map((remotePage) {
          // Check if this page is connected in backend
          final backendPage = backendPages.firstWhere(
            (backend) => backend.id == remotePage.id,
            orElse: () => FacebookPageModel(
              id: remotePage.id,
              name: remotePage.name,
              isSelected: false,
            ),
          );
          
          // Check local storage for additional info
          final localPage = localPages.firstWhere(
            (local) => local.id == remotePage.id,
            orElse: () => remotePage,
          );
          
          return FacebookPageModel(
            id: remotePage.id,
            name: remotePage.name,
            accessToken: backendPage.accessToken ?? localPage.accessToken,
            isSelected: backendPage.isSelected || localPage.isSelected,
            picture: remotePage.picture ?? backendPage.picture ?? localPage.picture,
          );
        }).toList();
        
        // Step 5: Save updated pages to local storage
        for (final page in mergedPages) {
          await localDataSource.saveConnectedPage(page);
        }

        return Right(mergedPages);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get Facebook pages: ${e.toString()}'));
      }
    } else {
      // Return cached data when offline
      try {
        final localPages = await localDataSource.getConnectedPages();
        return Right(localPages);
      } catch (e) {
        return const Left(NetworkFailure('No internet connection and no cached data available'));
      }
    }
  }

  @override
  Future<Either<Failure, bool>> connectFacebookPage(String pageId) async {
    if (await networkInfo.isConnected) {
      try {
        final accessToken = await localDataSource.getFacebookAccessToken();
        if (accessToken == null) {
          return const Left(AuthFailure('No Facebook access token found'));
        }

        // Step 1: Get all Facebook pages to find the page name
        final facebookPages = await remoteDataSource.getFacebookPages(accessToken);
        final targetPage = facebookPages.firstWhere(
          (page) => page.id == pageId,
          orElse: () => FacebookPageModel(
            id: pageId,
            name: 'Facebook Page',
            isSelected: false,
          ),
        );
        
        // Step 2: Get page access token from Facebook
        final pageTokenData = await remoteDataSource.getPageAccessToken(pageId, accessToken);
        final pageAccessToken = pageTokenData['access_token'] as String;
        
        // Step 3: Call backend API to connect the page (this is the key step)
        await remoteDataSource.connectPageToBackend(
          pageId, 
          pageAccessToken, 
          targetPage.name,
        );
        
        // Step 4: Update local storage after successful backend connection
        final updatedPage = FacebookPageModel(
          id: targetPage.id,
          name: targetPage.name,
          accessToken: pageAccessToken,
          isSelected: true,
          picture: targetPage.picture,
        );
        await localDataSource.saveConnectedPage(updatedPage);

        return const Right(true);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to connect Facebook page: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> disconnectFacebookPage(String pageId) async {
    try {
      await localDataSource.removeConnectedPage(pageId);
      return const Right(true);
    } catch (e) {
      return Left(CacheFailure('Failed to disconnect Facebook page: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> togglePageChatAcceptance(String pageId, bool accept) async {
    try {
      await localDataSource.updatePageConnectionStatus(pageId, accept);
      return const Right(true);
    } catch (e) {
      return Left(CacheFailure('Failed to update page settings: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> getFacebookAuthUrl() async {
    try {
      final result = await remoteDataSource.loginWithFacebook();
      
      if (result.status == LoginStatus.success && result.accessToken != null) {
        await localDataSource.saveFacebookAccessToken(result.accessToken!.tokenString);
        return Right(result.accessToken!.tokenString);
      } else if (result.status == LoginStatus.cancelled) {
        return const Left(FacebookAuthFailure('Login cancelled by user'));
      } else {
        return Left(FacebookAuthFailure(result.message ?? 'Facebook authentication failed'));
      }
    } catch (e) {
      if (e is ServerFailure) {
        return Left(FacebookAuthFailure(e.message));
      }
      return Left(FacebookAuthFailure('Facebook authentication error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> handleFacebookCallback(String code) async {
    try {
      // In a real implementation, you would exchange the code for an access token
      // For now, we'll assume the token is already available
      return const Right(true);
    } catch (e) {
      return Left(FacebookAuthFailure('Failed to handle Facebook callback: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<FacebookPage>>> getAllPages(String mainSuperAdminId, String source, {bool? onlySelected}) async {
    if (await networkInfo.isConnected) {
      try {
        final pages = await remoteDataSource.getAllPages(mainSuperAdminId, source, onlySelected: onlySelected);
        return Right(pages);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get all pages: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> addPages(List<Map<String, dynamic>> pages) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.addPages(pages);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to add pages: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> connectPage(String pageId) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.connectPage(pageId);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to connect page: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
  @override
  Future<Either<Failure, String>> getFacebookOAuthUrl() async {
    try {
      final url = await remoteDataSource.getFacebookOAuthUrl();
      return Right(url);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  @override
  Future<Either<Failure, Map<String, dynamic>>> exchangeFacebookToken(String shortLivedToken, String userId) async {
    try {
      final data = await remoteDataSource.exchangeFacebookToken(shortLivedToken, userId);
      return Right(data);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  @override
  Future<Either<Failure, Map<String, dynamic>>> subscribeFacebookPages(List<String> pageIds, List<String> accessTokens) async {
    try {
      final data = await remoteDataSource.subscribeFacebookPages(pageIds, accessTokens);
      return Right(data);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  @override
  Future<Either<Failure, bool>> disconnectPage(String pageId) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.disconnectPage(pageId);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to disconnect page: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> deletePage(String pageId) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.deletePage(pageId);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to delete page: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, String?>> getFacebookAccessToken() async {
    try {
      final token = await localDataSource.getFacebookAccessToken();
      return Right(token);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveFacebookAccessToken(String token) async {
    try {
      await localDataSource.saveFacebookAccessToken(token);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getUserProfile(String accessToken) async {
    try {
      final profile = await remoteDataSource.getUserProfile(accessToken);
      return Right(profile);
    } catch (e) {
      if (e is ServerFailure) return Left(e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> checkOAuthStatus(String accessToken) async {
    try {
      final status = await remoteDataSource.checkOAuthStatus(accessToken);
      return Right(status);
    } catch (e) {
      if (e is ServerFailure) return Left(e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getPageAccessToken(String pageId, String userAccessToken) async {
    try {
      final tokenData = await remoteDataSource.getPageAccessToken(pageId, userAccessToken);
      return Right(tokenData);
    } catch (e) {
      if (e is ServerFailure) return Left(e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> getCurrentAccessToken() async {
    try {
      final accessToken = await remoteDataSource.getCurrentAccessToken();
      return Right(accessToken?.tokenString);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<FacebookPage>>> getWhatsAppBusinessAccounts(String accessToken) async {
    try {
      final accounts = await remoteDataSource.getWhatsAppBusinessAccounts(accessToken);
      return Right(accounts);
    } catch (e) {
      if (e is ServerFailure) return Left(e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getWabaDetails(String wabaId, String accessToken) async {
    try {
      final details = await remoteDataSource.getWabaDetails(wabaId, accessToken);
      return Right(details);
    } catch (e) {
      if (e is ServerFailure) return Left(e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getPhoneNumberDetails(String phoneNumberId, String accessToken) async {
    try {
      final details = await remoteDataSource.getPhoneNumberDetails(phoneNumberId, accessToken);
      return Right(details);
    } catch (e) {
      if (e is ServerFailure) return Left(e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getWhatsAppBusinessProfile(String phoneNumberId, String accessToken) async {
    try {
      final profile = await remoteDataSource.getWhatsAppBusinessProfile(phoneNumberId, accessToken);
      return Right(profile);
    } catch (e) {
      if (e is ServerFailure) return Left(e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> subscribeAppToWaba(String wabaId, String businessToken) async {
    try {
      final success = await remoteDataSource.subscribeAppToWaba(wabaId, businessToken);
      return Right(success);
    } catch (e) {
      if (e is ServerFailure) return Left(e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> registerPhoneNumber(String phoneNumberId, String businessToken, String pin) async {
    try {
      final success = await remoteDataSource.registerPhoneNumber(phoneNumberId, businessToken, pin);
      return Right(success);
    } catch (e) {
      if (e is ServerFailure) return Left(e);
      return Left(ServerFailure(e.toString()));
    }
  }
  
  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.revokeFacebookAccess();
      await localDataSource.clearFacebookData();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Logout failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> clearFacebookData() async {
    try {
      await localDataSource.clearFacebookData();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Clear data failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> authenticateWithFacebook() async {
    try {
      final result = await remoteDataSource.loginWithFacebook();

      if (result.status == LoginStatus.success && result.accessToken != null) {
        // Persist token locally for future calls
        await localDataSource.saveFacebookAccessToken(result.accessToken!.tokenString);
        return Right(result.accessToken!.tokenString);
      } else if (result.status == LoginStatus.cancelled) {
        return const Left(FacebookAuthFailure('Login cancelled by user'));
      } else {
        return Left(FacebookAuthFailure(result.message ?? 'Facebook authentication failed'));
      }
    } catch (e) {
      if (e is ServerFailure) {
        return Left(FacebookAuthFailure(e.message));
      }
      return Left(FacebookAuthFailure('Facebook authentication error: ${e.toString()}'));
    }
  }

}
