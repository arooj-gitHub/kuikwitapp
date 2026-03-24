import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;

import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, User>> signIn(String email, String password) async {
    if (await networkInfo.isConnected) {
      try {
        final userData = await remoteDataSource.login(email, password);
        return Right(UserModel.fromJson(userData));
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, User>> signUp(String email, String password, String name) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.signUp(email, password, name);
        if (result['success'] == true) {
          // Usually signup might return user data or just success. 
          // If it returns parsed data in 'result' (String), we might need to parse it.
          final parsed = jsonDecode(result['result']);
          return Right(UserModel.fromJson(parsed));
        } else {
          return Left(ServerFailure(result['error'] ?? result['message'] ?? 'Signup failed'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> signOut() async {
    // Implement sign out logic (clear local storage handled by provider/helper)
    return const Right(true);
  }

  @override
  Future<Either<Failure, bool>> checkLoginStatus() async {
    // Check login status logic
    return const Right(false);
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    // Get current user logic
    return const Right(null);
  }

  @override
  Future<Either<Failure, bool>> resetPassword(String email) async {
    // Reset password logic
    return const Right(true);
  }

  @override
  Future<Either<Failure, bool>> confirmEmail(String email, String code) async {
    // Confirm email logic
    return const Right(true);
  }

  @override
  Future<Either<Failure, User>> loginWithGoogle() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      final googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
        serverClientId: '47068693234-t5tto07jn0v1kn06akr15837l903e5is.apps.googleusercontent.com',
      );

      final account = await googleSignIn.signIn();
      if (account == null) return const Left(AuthFailure('Google login cancelled'));

      final googleAuth = await account.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) return const Left(AuthFailure('Failed to get Google ID Token'));

      // Following the existing pattern in the project for Google login
      // Using REST endpoint /auth/google as seen in the widgets
      final url = Uri.parse('https://app.kuikwit.com:8081/auth/google');
      debugPrint("Verifying token with: $url");
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $idToken',
        },
      );

      debugPrint("Backend Response Status: ${response.statusCode}");
      debugPrint("Backend Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return Right(UserModel.fromJson(data));
      } else {
        return Left(ServerFailure('Google verification failed: ${response.body}'));
      }
    } catch (e) {
      debugPrint("Google login error: $e");
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> loginWithFacebook() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      final result = await FacebookAuth.instance.login(
        permissions: ['public_profile', 'email'],
      );

      if (result.status == LoginStatus.success) {
        final accessToken = result.accessToken!.tokenString;
        
        // Use the GraphQL mutation as per React app
        final res = await remoteDataSource.facebookBusinessLogin(accessToken);
        
        if (res['success'] == true) {
          final parsed = jsonDecode(res['result']);
          return Right(UserModel.fromJson(parsed));
        } else {
          return Left(ServerFailure(res['error'] ?? 'Facebook login failed'));
        }
      } else if (result.status == LoginStatus.cancelled) {
        return const Left(AuthFailure('Facebook login cancelled'));
      } else {
        return Left(AuthFailure(result.message ?? 'Facebook login failed'));
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> loginWithInstagram() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }

    try {
      // Instagram OAuth URL construction
      // client_id=1434805831304870 (as per AppConstants.facebookAppId or specific IG ID)
      // redirect_uri=https://app.kuikwit.com/auth/instagram/callback
      
      const clientId = '1434805831304870'; // From express.json production
      const redirectUri = 'https://app.kuikwit.com/auth/instagram/callback';
      const scope = 'instagram_business_basic,instagram_business_manage_messages,instagram_business_manage_comments,instagram_business_content_publish,instagram_business_manage_insights';
      
      final url = 'https://www.instagram.com/oauth/authorize'
          '?force_reauth=true'
          '&client_id=$clientId'
          '&redirect_uri=$redirectUri'
          '&response_type=code'
          '&scope=$scope';

      final result = await FlutterWebAuth2.authenticate(
        url: url,
        callbackUrlScheme: "kuikwit", // This must be registered in AndroidManifest.xml and Info.plist
      );

      final code = Uri.parse(result).queryParameters['code'];
      if (code == null) return const Left(AuthFailure('No code received from Instagram'));

      // Use the GraphQL mutation as per React app
      final res = await remoteDataSource.instagramLogin(code);
      
      if (res['success'] == true) {
        final parsed = jsonDecode(res['result']);
        return Right(UserModel.fromJson(parsed));
      } else {
        return Left(ServerFailure(res['error'] ?? 'Instagram login failed'));
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
