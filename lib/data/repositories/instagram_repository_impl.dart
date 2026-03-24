import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/instagram_page.dart';
import '../../domain/repositories/instagram_repository.dart';
import '../datasources/instagram_local_datasource.dart';
import '../datasources/instagram_remote_datasource.dart';
import '../models/instagram_page_model.dart';

class InstagramRepositoryImpl implements InstagramRepository {
  final InstagramRemoteDataSource remoteDataSource;
  final InstagramLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  InstagramRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, String>> exchangeInstagramToken(String shortLivedToken) async {
    if (await networkInfo.isConnected) {
      try {
        final longLivedToken = await remoteDataSource.exchangeInstagramToken(shortLivedToken);
        return Right(longLivedToken);
      } catch (e) {
        if (e is ServerFailure) return Left(e);
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, String>> authenticate() async {
    if (await networkInfo.isConnected) {
      try {
        // Updated: loginWithInstagram now returns String? token directly
        final String? accessToken = await remoteDataSource.loginWithInstagram();

        if (accessToken != null) {
          return Right(accessToken);
        } else {
          return const Left(AuthFailure('Login cancelled or failed'));
        }
      } on AuthFailure catch (e) {
        return Left(AuthFailure(e.message));
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure("Something went wrong"));
    }
  }

  @override
  Future<Either<Failure, List<InstagramPage>>> getInstagramAccounts() async {
    if (await networkInfo.isConnected) {
      try {
        final accessToken = await localDataSource.getInstagramAccessToken();
        if (accessToken == null) {
          return const Left(AuthFailure('No Instagram access token found'));
        }

        // Step 1: Get accounts from Instagram Graph API
        final remoteAccounts = await remoteDataSource.getInstagramAccounts(accessToken);
        
        // Step 2: Get local accounts
        final localAccounts = await localDataSource.getConnectedAccounts();
        
        // Step 3: Try to get connected accounts from backend
        List<InstagramPageModel> backendAccounts = [];
        try {
          backendAccounts = await remoteDataSource.getConnectedAccountsFromBackend();
        } catch (e) {
          // If backend call fails, continue with local data
        }
        
        // Step 4: Merge Instagram accounts with backend and local data
        final mergedAccounts = remoteAccounts.map((remoteAccount) {
          // Check if this account is connected in backend
          final backendAccount = backendAccounts.firstWhere(
            (backend) => backend.id == remoteAccount.id,
            orElse: () => InstagramPageModel(
              id: remoteAccount.id,
              name: remoteAccount.name,
              isConnected: false,
            ),
          );
          
          // Check local storage for additional info
          final localAccount = localAccounts.firstWhere(
            (local) => local.id == remoteAccount.id,
            orElse: () => remoteAccount,
          );
          
          return InstagramPageModel(
            id: remoteAccount.id,
            name: remoteAccount.name,
            accessToken: backendAccount.accessToken ?? localAccount.accessToken,
            isConnected: backendAccount.isConnected || localAccount.isConnected,
            picture: remoteAccount.picture ?? backendAccount.picture ?? localAccount.picture,
          );
        }).toList();
        
        // Step 5: Save updated accounts to local storage
        for (final account in mergedAccounts) {
          await localDataSource.saveConnectedAccount(account);
        }

        return Right(mergedAccounts);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get Instagram accounts: ${e.toString()}'));
      }
    } else {
      // Return cached data when offline
      try {
        final localAccounts = await localDataSource.getConnectedAccounts();
        return Right(localAccounts);
      } catch (e) {
        return const Left(NetworkFailure('No internet connection and no cached data available'));
      }
    }
  }

  @override
  Future<Either<Failure, List<InstagramPage>>> getInstagramAccountsWithToken(String token) async {
    if (await networkInfo.isConnected) {
      try {
        debugPrint('📡 Fetching Instagram pages with fresh token: ${token.substring(0, token.length.clamp(0, 10))}...');
        // Pass the token DIRECTLY — do not read from local storage, which may
        // still hold a stale AY... session token from the previous web-app session.
        final remoteAccounts = await remoteDataSource.getInstagramAccounts(token);
        return Right(remoteAccounts);
      } catch (e) {
        if (e is ServerFailure) return Left(e);
        return Left(ServerFailure('Failed to get Instagram accounts: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> connectInstagramAccount(String accountId) async {
    if (await networkInfo.isConnected) {
      try {
        final accessToken = await localDataSource.getInstagramAccessToken();
        if (accessToken == null) {
          return const Left(AuthFailure('No Instagram access token found'));
        }

        // Get account access token
        final accountTokenData = await remoteDataSource.getAccountAccessToken(accountId, accessToken);
        final accountAccessToken = accountTokenData['access_token'] as String;
        
        // Call backend API to connect the account
        await remoteDataSource.connectAccount(accountId);
        
        // Update local storage after successful backend connection
        final accounts = await remoteDataSource.getInstagramAccounts(accessToken);
        final targetAccount = accounts.firstWhere(
          (account) => account.id == accountId,
          orElse: () => InstagramPageModel(
            id: accountId,
            name: 'Instagram Account',
            isConnected: false,
          ),
        );
        
        final updatedAccount = InstagramPageModel(
          id: targetAccount.id,
          name: targetAccount.name,
          accessToken: accountAccessToken,
          isConnected: true,
          picture: targetAccount.picture,

        );
        await localDataSource.saveConnectedAccount(updatedAccount);

        return const Right(true);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to connect Instagram account: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> disconnectInstagramAccount(String accountId) async {
    try {
      await localDataSource.removeConnectedAccount(accountId);
      return const Right(true);
    } catch (e) {
      return Left(CacheFailure('Failed to disconnect Instagram account: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleAccountChatAcceptance(String accountId, bool accept) async {
    try {
      await localDataSource.updateAccountConnectionStatus(accountId, accept);
      return const Right(true);
    } catch (e) {
      return Left(CacheFailure('Failed to update account settings: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> getInstagramAuthUrl() async {
    try {
      final url = await remoteDataSource.getInstagramOAuthUrl();
      return Right(url);
    } catch (e) {
      return Left(AuthFailure('Instagram authentication error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> handleInstagramCallback(String code) async {
    try {
      return const Right(true);
    } catch (e) {
      return Left(AuthFailure('Failed to handle Instagram callback: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<InstagramPage>>> getAllAccounts(String mainSuperAdminId, String source, {bool? onlySelected}) async {
    if (await networkInfo.isConnected) {
      try {
        final accounts = await remoteDataSource.getAllAccounts(mainSuperAdminId, source, onlySelected: onlySelected);
        return Right(accounts);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to get all accounts: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> addAccounts(List<Map<String, dynamic>> accounts) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.addAccounts(accounts);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to add accounts: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> connectAccount(String accountId) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.connectAccount(accountId);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to connect account: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> disconnectAccount(String accountId) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.disconnectAccount(accountId);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to disconnect account: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteAccount(String accountId) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.deleteAccount(accountId);
        return Right(result);
      } catch (e) {
        if (e is ServerFailure) {
          return Left(e);
        }
        return Left(ServerFailure('Failed to delete account: ${e.toString()}'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, String?>> getInstagramAccessToken() async {
    try {
      final token = await localDataSource.getInstagramAccessToken();
      return Right(token);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveInstagramAccessToken(String token) async {
    try {
      await localDataSource.saveInstagramAccessToken(token);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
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
  Future<Either<Failure, Map<String, dynamic>>> getAccountAccessToken(String accountId, String userAccessToken) async {
    try {
      final tokenData = await remoteDataSource.getAccountAccessToken(accountId, userAccessToken);
      return Right(tokenData);
    } catch (e) {
      if (e is ServerFailure) return Left(e);
      return Left(ServerFailure(e.toString()));
    }
  }
  @override
  Future<Either<Failure, void>> clearInstagramData() async {
    try {
      await localDataSource.clearInstagramData();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> revokeInstagramAccess() async {
    try {
      await remoteDataSource.revokeInstagramAccess();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
