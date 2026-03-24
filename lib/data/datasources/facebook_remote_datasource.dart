import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../models/facebook_page_model.dart';

abstract class FacebookRemoteDataSource {
  // Facebook login / tokens
  Future<LoginResult> loginWithFacebook();
  Future<AccessToken?> getCurrentAccessToken();
  Future<Map<String, dynamic>> getFacebookUserData(String accessToken);

  // Facebook pages & backend sync
  Future<List<FacebookPageModel>> getFacebookPages(String accessToken);
  Future<Map<String, dynamic>> getPageAccessToken(String pageId, String userAccessToken);
  Future<void> revokeFacebookAccess();
  Future<Map<String, dynamic>> getUserProfile(String accessToken);
  Future<Map<String, dynamic>> checkOAuthStatus(String accessToken);
  Future<Map<String, dynamic>> getFacebookAccessTokenFromCode(String code);
  Future<bool> connectPageToBackend(String pageId, String pageAccessToken, String pageName);
  Future<List<FacebookPageModel>> getConnectedPagesFromBackend();
  Future<List<FacebookPageModel>> getAllPages(
      String mainSuperAdminId,
      String source, {
        bool? onlySelected,
      });
  Future<bool> addPages(List<Map<String, dynamic>> pages);
  Future<bool> connectPage(String pageId);
  Future<bool> disconnectPage(String pageId);
  Future<bool> deletePage(String pageId);
  Future<bool> reportErrorMessage(List<Map<String, dynamic>> input);

  // OAuth URL for WebView (matches React config_id flow)
  Future<String> getFacebookOAuthUrl();

  // Token exchange + webhooks (same as React)
  Future<Map<String, dynamic>> exchangeFacebookToken(String shortLivedToken, String userId);
  Future<Map<String, dynamic>> subscribeFacebookPages(List<String> pageIds, List<String> accessTokens);

  // WhatsApp-specific helpers
  Future<List<FacebookPageModel>> getWhatsAppBusinessAccounts(String accessToken);
  Future<Map<String, dynamic>> getWabaDetails(String wabaId, String accessToken);
  Future<Map<String, dynamic>> getPhoneNumberDetails(String phoneNumberId, String accessToken);
  Future<Map<String, dynamic>> getWhatsAppBusinessProfile(String phoneNumberId, String accessToken);
  Future<bool> subscribeAppToWaba(String wabaId, String businessToken);
  Future<bool> registerPhoneNumber(String phoneNumberId, String businessToken, String pin);
}

class FacebookRemoteDataSourceImpl implements FacebookRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  FacebookRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  static const String _graphBaseUrl = 'https://graph.facebook.com/v22.0';

  // -------------------------
  // OAuth URL (WebView flow) – mirrors web (config_id)
  // -------------------------
  @override
  Future<String> getFacebookOAuthUrl() async {
    final String appId = AppConstants.facebookAppId;
    final String configId = AppConstants.facebookConfigId;
    final String redirectUri = AppConstants.facebookRedirectUri;

    // Business Login (config_id) handles extended permissions.
    // Requesting excessive scope in the URL can cause 'Feature Unavailable'.
    final Map<String, String> queryParameters = {
      'client_id': appId,
      'config_id': configId,
      'redirect_uri': redirectUri,
      'response_type': 'token',
      'auth_type': 'reauthenticate',
      'scope': 'email,public_profile',
      'display': 'touch',
      'override_default_response_type': 'true',
    };

    // Use /dialog/oauth without versioning in the path for maximum compatibility.
    final Uri uri = Uri.https('www.facebook.com', '/dialog/oauth', queryParameters);
    debugPrint('🔗 Generated Facebook Auth URL: ${uri.toString()}');
    return uri.toString();
  }

  // -------------------------
  // Token from code (used by WhatsApp embedded signup)
  // -------------------------
  @override
  Future<Map<String, dynamic>> getFacebookAccessTokenFromCode(String code) async {
    try {
      final uri = Uri.parse('$_graphBaseUrl/oauth/access_token').replace(
        queryParameters: {
          'client_id': AppConstants.facebookAppId,
          'client_secret': '', // fill securely if needed
          'code': code,
        },
      );
      final response = await http.get(uri);
      final data = jsonDecode(response.body);
      if (response.statusCode != 200) {
        throw ServerFailure(data['error']?['message'] ?? 'Token exchange failed');
      }
      return data;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Token exchange error: ${e.toString()}');
    }
  }

  // -------------------------
  // WhatsApp: list WABA accounts
  // -------------------------
  @override
  Future<List<FacebookPageModel>> getWhatsAppBusinessAccounts(String accessToken) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_graphBaseUrl/me?fields=whatsapp_business_accounts{id,name,phone_numbers{id,display_phone_number,verified_name}}&access_token=${Uri.encodeComponent(accessToken)}',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final wabaList = data['whatsapp_business_accounts']?['data'] as List? ?? [];
        final List<FacebookPageModel> results = [];

        for (var waba in wabaList) {
          final phoneNumbers = waba['phone_numbers']?['data'] as List? ?? [];
          final wabaName = waba['name'] ?? 'WhatsApp Account';

          for (var phone in phoneNumbers) {
            results.add(
              FacebookPageModel(
                id: phone['id'].toString(),
                name: phone['display_phone_number'] ?? phone['verified_name'] ?? wabaName,
                accessToken: accessToken,
                isSelected: false,
              ),
            );
          }
        }

        return results;
      }
      return [];
    } catch (e) {
      debugPrint('❌ Fetch error: $e');
      return [];
    }
  }

  // -------------------------
  // Native Facebook login (Flutter, Facebook-only)
  // -------------------------
  @override
  Future<LoginResult> loginWithFacebook() async {
    try {
      return await FacebookAuth.instance.login(
        permissions: [
          'email',
          'public_profile',
          'pages_show_list',
          'pages_read_engagement',
        ],
      );
    } catch (e) {
      throw ServerFailure('Facebook login failed: ${e.toString()}');
    }
  }

  @override
  Future<AccessToken?> getCurrentAccessToken() async {
    try {
      return await FacebookAuth.instance.accessToken;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>> getFacebookUserData(String accessToken) async {
    try {
      return await FacebookAuth.instance.getUserData();
    } catch (e) {
      throw ServerFailure('Failed to get Facebook user data: ${e.toString()}');
    }
  }

  // -------------------------
  // Facebook pages
  // -------------------------
  @override
  Future<List<FacebookPageModel>> getFacebookPages(String accessToken) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_graphBaseUrl/me/accounts?fields=name,picture.type(large),access_token&access_token=${Uri.encodeComponent(accessToken)}',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> pagesData = data['data'] ?? [];

        return pagesData
            .map(
              (pageJson) =>
              FacebookPageModel.fromFacebookGraphApi(pageJson as Map<String, dynamic>),
        )
            .toList();
      } else {
        final errorData = jsonDecode(response.body);
        throw ServerFailure(
          errorData['error']?['message'] ?? 'Failed to get Facebook pages',
        );
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get Facebook pages: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> getPageAccessToken(
      String pageId,
      String userAccessToken,
      ) async {
    try {
      final response = await http.get(
        Uri.parse('$_graphBaseUrl/$pageId?fields=access_token&access_token=${Uri.encodeComponent(userAccessToken)}'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'access_token': data['access_token'], 'page_id': pageId};
      } else {
        final errorData = jsonDecode(response.body);
        throw ServerFailure(
          errorData['error']?['message'] ?? 'Failed to get page access token',
        );
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get page access token: ${e.toString()}');
    }
  }

  // -------------------------
  // Basic revoke / profile / token status
  // -------------------------
  @override
  Future<void> revokeFacebookAccess() async {
    try {
      await FacebookAuth.instance.logOut();
    } catch (e) {
      throw ServerFailure('Failed to revoke Facebook access: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> getUserProfile(String accessToken) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_graphBaseUrl/me?access_token=${Uri.encodeComponent(accessToken)}&fields=id,name,email,picture.width(640).height(640)',
        ),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw ServerFailure(
          errorData['error']?['message'] ?? 'Failed to get user profile',
        );
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get user profile: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> checkOAuthStatus(String accessToken) async {
    try {
      final uri = Uri.parse('https://www.facebook.com/x/oauth/status').replace(
        queryParameters: {
          'client_id': AppConstants.facebookAppId,
          'input_token': accessToken,
          'origin': '1',
          'sdk': 'joey',
          'wants_cookie_data': 'true',
        },
      );
      final response = await http.get(uri);
      if (response.statusCode == 200 && response.body.trim().isNotEmpty) {
        return jsonDecode(response.body);
      }
      return {};
    } catch (e) {
      debugPrint('⚠️ [checkOAuthStatus] Error: $e');
      return {};
    }
  }

  // -------------------------
  // Backend helpers
  // -------------------------
  @override
  Future<bool> connectPageToBackend(
      String pageId,
      String pageAccessToken,
      String pageName,
      ) async {
    const String mutation = r'''
        mutation ConnectFacebookPage($pageId: String!, $pageAccessToken: String!, $pageName: String!) {
          connectFacebookPage(pageId: $pageId, pageAccessToken: $pageAccessToken, pageName: $pageName) {
            success
            error
            message
          }
        }
      ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {
          'pageId': pageId,
          'pageAccessToken': pageAccessToken,
          'pageName': pageName,
        },
      ),
    );

    if (result.hasException) {
      throw ServerFailure(result.exception.toString());
    }
    return result.data?['connectFacebookPage']?['success'] == true;
  }

  @override
  Future<List<FacebookPageModel>> getConnectedPagesFromBackend() async {
    const String query = r'''
        query subscribeFacebookPages {
          subscribeFacebookPages {
            success
            error
            data {
              pageId
              pageName
              pageAccessToken
              isConnected
              picture
            }
          }
        }
      ''';

    final result = await client.query(QueryOptions(document: gql(query)));
    if (result.hasException) {
      throw ServerFailure(result.exception.toString());
    }

    final List<dynamic> pagesData =
        result.data?['subscribeFacebookPages']?['data'] ?? [];

    return pagesData
        .map(
          (pageJson) => FacebookPageModel(
        id: pageJson['pageId'].toString(),
        name: pageJson['pageName'].toString(),
        accessToken: pageJson['pageAccessToken']?.toString(),
        isSelected: pageJson['isConnected'] == true,
        picture: pageJson['picture']?.toString(),
      ),
    )
        .toList();
  }

  @override
  Future<List<FacebookPageModel>> getAllPages(
      String mainSuperAdminId,
      String source, {
        bool? onlySelected,
      }) async {
    const String query = r'''
        query getAllPages($mainSuperAdminId: ID!, $source: String!, $onlySelected: Boolean) {
          getAllPages(mainSuperAdminId: $mainSuperAdminId, source: $source, onlySelected: $onlySelected) {
            success
            error
            result {
              id
              name
              pageId
              accesstoken
              picture
              isSelected
            }
          }
        }
      ''';

    final result = await client.query(
      QueryOptions(
        document: gql(query),
        variables: {
          'mainSuperAdminId': int.parse(mainSuperAdminId),
          'source': source,
          'onlySelected': onlySelected,
        },
      ),
    );

    if (result.hasException) {
      throw ServerFailure(result.exception.toString());
    }

    final List<dynamic> pagesData =
        result.data?['getAllPages']?['result'] ?? [];

    return pagesData
        .map(
          (pageJson) => FacebookPageModel(
        id: pageJson['pageId']?.toString() ?? pageJson['id'].toString(),
        name: pageJson['name'] ?? '',
        accessToken: pageJson['accesstoken']?.toString(),
        isSelected: pageJson['isSelected'] == true,
        picture: pageJson['picture']?.toString(),
      ),
    )
        .toList();
  }

  @override
  Future<bool> addPages(List<Map<String, dynamic>> pages) async {
    const String mutation = r'''
        mutation addPages($input: [pages_insertion_data!]) {
          addpages(input: $input) {
            success
            error
          }
        }
      ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {'input': pages},
      ),
    );

    if (result.hasException) {
      throw ServerFailure(result.exception.toString());
    }

    return result.data?['addpages']?['success'] == true ||
        result.data?['addpages']?['success'] == 1;
  }

  @override
  Future<bool> connectPage(String pageId) async {
    const String mutation = r'''
        mutation connectPage($pageId: String!) {
          connectPage(pageId: $pageId) {
            success
            error
          }
        }
      ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {'pageId': pageId},
      ),
    );

    return result.data?['connectPage']?['success'] == true ||
        result.data?['connectPage']?['success'] == 1;
  }

  @override
  Future<bool> disconnectPage(String pageId) async {
    const String mutation = r'''
        mutation disconnectPage($pageId: String!) {
          disconnectPage(pageId: $pageId) {
            success
            error
          }
        }
      ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {'pageId': pageId},
      ),
    );

    return result.data?['disconnectPage']?['success'] == true ||
        result.data?['disconnectPage']?['success'] == 1;
  }

  @override
  Future<bool> deletePage(String pageId) async {
    const String mutation = r'''
        mutation deletepage($pageId: String!) {
          deletepage(pageId: $pageId) {
            success
            error
          }
        }
      ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {'pageId': pageId},
      ),
    );

    return result.data?['deletepage']?['success'] == true ||
        result.data?['deletepage']?['success'] == 1;
  }

  @override
  Future<bool> reportErrorMessage(List<Map<String, dynamic>> input) async {
    const String mutation = r'''
        mutation ReportingErrorMessage($input: [error_reporting_insertion_data!]) {
          reportingErrorMessage(input: $input) {
            success
            error
            result
          }
        }
      ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {'input': input},
      ),
    );

    return result.data?['reportingErrorMessage']?['success'] == true;
  }

  // -------------------------
  // WhatsApp Helpers
  // -------------------------
  @override
  Future<Map<String, dynamic>> getWabaDetails(
      String wabaId,
      String accessToken,
      ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_graphBaseUrl/$wabaId?fields=name,status,business_verification_status&access_token=$accessToken',
        ),
      );
      final data = jsonDecode(response.body);
      if (data['error'] != null) {
        throw ServerFailure(data['error']?['message'] ?? 'Meta API error');
      }
      return data;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('WABA fetch error: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getPhoneNumberDetails(
      String phoneNumberId,
      String accessToken,
      ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_graphBaseUrl/$phoneNumberId?fields=verified_name,display_phone_number,status,code_verification_status,quality_rating,webhook_configuration&access_token=$accessToken',
        ),
      );
      final data = jsonDecode(response.body);
      if (data['error'] != null) {
        throw ServerFailure(data['error']?['message'] ?? 'Meta API error');
      }
      return data;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Phone details fetch error: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getWhatsAppBusinessProfile(
      String phoneNumberId,
      String accessToken,
      ) async {
    try {
      final response = await http.get(
        Uri.parse('$_graphBaseUrl/$phoneNumberId/whatsapp_business_profile'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      final data = jsonDecode(response.body);
      if (data['error'] != null) {
        throw ServerFailure(data['error']?['message'] ?? 'Meta API error');
      }
      return data;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('WABA Profile fetch error: $e');
    }
  }

  @override
  Future<bool> subscribeAppToWaba(String wabaId, String businessToken) async {
    try {
      final response = await http.post(
        Uri.parse('$_graphBaseUrl/$wabaId/subscribed_apps'),
        headers: {'Authorization': 'Bearer $businessToken'},
      );
      return jsonDecode(response.body)['success'] == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> registerPhoneNumber(
      String phoneNumberId,
      String businessToken,
      String pin,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('$_graphBaseUrl/$phoneNumberId/register'),
        headers: {
          'Authorization': 'Bearer $businessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'messaging_product': 'whatsapp',
          'pin': pin,
          'verification_method': 'SMS',
        }),
      );
      return jsonDecode(response.body)['success'] == true;
    } catch (_) {
      return false;
    }
  }

  // -------------------------
  // Token exchange + page subscription (match React)
  // -------------------------
  @override
  Future<Map<String, dynamic>> exchangeFacebookToken(
      String shortLivedToken,
      String userId,
      ) async {
    const String mutation = r'''
        mutation ExchangeFacebookToken($shortLivedToken: String!, $userId: String!) {
          exchangeFacebookToken(shortLivedToken: $shortLivedToken, userId: $userId) {
            success
            error
            longLivedToken
            expiresIn
          }
        }
      ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {
          'shortLivedToken': shortLivedToken,
          'userId': userId,
        },
      ),
    );

    if (result.hasException) {
      throw ServerFailure(result.exception.toString());
    }
    return result.data?['exchangeFacebookToken'] ?? {};
  }

  @override
  Future<Map<String, dynamic>> subscribeFacebookPages(
      List<String> pageIds,
      List<String> accessTokens,
      ) async {
    const String mutation = r'''
        mutation SubscribeFacebookPages($pageIds: [String!]!, $accessTokens: [String!]!) {
          subscribeFacebookPages(pageIds: $pageIds, accessTokens: $accessTokens) {
            success
            error
            result
          }
        }
      ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {
          'pageIds': pageIds,
          'accessTokens': accessTokens,
        },
      ),
    );

    if (result.hasException) {
      throw ServerFailure(result.exception.toString());
    }
    return result.data?['subscribeFacebookPages'] ?? {};
  }
}
