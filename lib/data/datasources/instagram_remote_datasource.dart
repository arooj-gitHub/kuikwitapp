import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/helper_functions.dart';
import '../models/instagram_page_model.dart';

abstract class InstagramRemoteDataSource {
  Future<AccessToken?> getCurrentAccessToken();
  Future<Map<String, dynamic>> getUserProfile(String accessToken);
  Future<Map<String, dynamic>> checkOAuthStatus(String accessToken);
  Future<List<InstagramPageModel>> getInstagramAccounts(String accessToken);
  Future<String> exchangeInstagramToken(String shortLivedToken);
  Future<Map<String, dynamic>> getAccountAccessToken(String accountId, String userAccessToken);
  Future<void> revokeInstagramAccess();
  Future<List<InstagramPageModel>> getConnectedAccountsFromBackend();
  Future<List<InstagramPageModel>> getAllAccounts(String mainSuperAdminId, String source, {bool? onlySelected});
  Future<bool> addAccounts(List<Map<String, dynamic>> accounts);
  Future<bool> connectAccount(String accountId);
  Future<bool> disconnectAccount(String accountId);
  Future<bool> deleteAccount(String accountId);
  Future<String?> loginWithInstagram();
  Future<String> getInstagramOAuthUrl();
}

class InstagramRemoteDataSourceImpl implements InstagramRemoteDataSource {
  final GraphQLClient Function() clientFactory;
  
  // Facebook App ID for Development (from express.json: FACEBOOK_APP_ID / FACEBOOK_CONFIG_ID)

  
  // Matches React's Redirect URI
  static String get _redirectUri => AppConstants.instagramRedirectUri;

  InstagramRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  @override
  Future<String?> loginWithInstagram() async {
    try {
      // ⚠️ KEY INSIGHT from React NotConnectedBox:
      // Instagram uses facebook_app_id but NO config_id.
      // config_id triggers the Business Extension "Edit Previous Settings" screen.
      // Instagram onboarding must go through the IG_API_ONBOARDING channel instead.
      // Auth type is 'rerequest' (not 'reauthenticate') matching React exactly.

      final scopes = [
        "public_profile",
        "email",
        "pages_show_list",
        "pages_read_engagement",
        "pages_manage_metadata",
        "business_management",
        "instagram_basic",
        "instagram_manage_messages",
      ].join(",");

      final String appId = AppConstants.facebookAppId;
      final String redirectUri = _redirectUri;

      final queryParams = {
        'client_id': appId,
        'display': 'touch',
        'extras': '{"setup":{"channel":"IG_API_ONBOARDING"}}',
        'redirect_uri': redirectUri,
        'response_type': 'token',
        'auth_type': 'rerequest',
        'scope': scopes,
        'ret': 'login',
        'fbapp_pres': '0',
        'override_default_response_type': 'true',
        'tp': 'unspecified',
        'cbt': DateTime.now().millisecondsSinceEpoch.toString(),
      };

      final uri = Uri.https('www.facebook.com', '/dialog/oauth', queryParams);
      final url = uri.toString();

      debugPrint('🔗 Instagram Auth URL: $url');

      // Open in WebView (ephemeral so no saved session causes the Edit Settings screen)
      final result = await FlutterWebAuth2.authenticate(
        url: url,
        callbackUrlScheme: 'kuikwit',
        options: const FlutterWebAuth2Options(preferEphemeral: true),
      );

      // After redirect, Facebook returns:
      // https://salesc.greenmarketing.us/settings/instagram#access_token=...&expires_in=...
      // React reads window.location.hash on the redirect page.
      // flutter_web_auth_2 captures the full redirect URL — parse the fragment.
      final uriResult = Uri.parse(result);
      String? accessToken;

      if (uriResult.hasFragment) {
        final params = Uri.splitQueryString(uriResult.fragment);
        accessToken = params['access_token'];
      }
      // Fallback: query string
      accessToken ??= uriResult.queryParameters['access_token'];

      if (accessToken != null) {
        debugPrint('✅ Instagram short-lived token captured');
        return accessToken;
      }

      final errorMsg = uriResult.queryParameters['error_message'];
      throw AuthFailure(errorMsg ?? 'No access token found in redirect');
    } catch (e) {
      if (e is AuthFailure) rethrow;
      if (e.toString().contains('Canceled') || e.toString().contains('cancelled')) {
        throw const AuthFailure('Login cancelled');
      }
      throw AuthFailure('Instagram login failed: ${e.toString()}');
    }
  }
  @override
  Future<String> getInstagramOAuthUrl() async {
    final scopes = [
      "public_profile",
      "email",
      "pages_show_list",
      "pages_read_engagement",
      "pages_manage_metadata",
      "business_management",
      "instagram_basic",
      "instagram_manage_messages",
    ].join(",");

    final String appId = AppConstants.facebookAppId;
    final String configId = AppConstants.facebookConfigId;
    final String redirectUri = _redirectUri;

    final queryParams = {
      'client_id': appId,
      'redirect_uri': redirectUri,
      'response_type': 'token',
      'auth_type': 'rerequest',
      'scope': scopes,
      'display': 'touch',
      'override_default_response_type': 'true',
    };

    final uri = Uri.https('www.facebook.com', '/dialog/oauth', queryParams);
    final url = uri.toString();

    debugPrint('🔗 Instagram Auth URL: $url');
    return url;
  }


  
  @override
  Future<AccessToken?> getCurrentAccessToken() async {
    try {
      final accessToken = await FacebookAuth.instance.accessToken;
      return accessToken;
    } catch (e) {
      throw ServerFailure('Failed to get Instagram access token: ${e.toString()}');
    }
  }

  @override
  Future<List<InstagramPageModel>> getInstagramAccounts(String accessToken) async {
    try {
      // Since this is a Facebook User Access Token (with IG scopes), 
      // we can use the standard Graph API endpoint as before.
      final response = await http.get(
        Uri.parse(
            'https://graph.facebook.com/v20.0/me/accounts?fields=id,name,access_token,picture,instagram_business_account{id,username,profile_picture_url}&access_token=${Uri.encodeComponent(accessToken)}'
        ),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('📊 Meta API /me/accounts response: ${jsonEncode(data)}');
        final List<dynamic> pagesData = data['data'] ?? [];

        List<InstagramPageModel> validAccounts = [];
        for (var page in pagesData) {
          if (page['instagram_business_account'] != null) {
            final instaData = page['instagram_business_account'];
            final pageAccessToken = page['access_token'];
            final pageId = page['id'];
             
            if (pageId != null && pageAccessToken != null) {
              await _subscribeToWebhooks(pageId, pageAccessToken);
            }
            
            final igUsername = instaData['username']?.toString() ?? 'Account';
            final fbPageName = page['name']?.toString() ?? 'Page';

            validAccounts.add(InstagramPageModel(
              id: instaData['id']?.toString() ?? '',
              name: "$fbPageName ($igUsername)",
              accessToken: pageAccessToken?.toString(),
              isConnected: false,
              picture: instaData['profile_picture_url']?.toString(),
            ));
          }
        }
        return validAccounts;
      } else {
        debugPrint('Graph API /me/accounts failed: ${response.statusCode} ${response.body}');
        throw ServerFailure('Failed to fetch accounts: ${response.body}');
      }
    } catch (e) {
      throw ServerFailure('Failed to get Instagram accounts: ${e.toString()}');
    }
  }

  @override
  Future<String> exchangeInstagramToken(String shortLivedToken) async {
    try {
      const String exchangeMutation = """
        mutation ExchangeInstagramToken(\$shortLivedToken: String!) {
          exchangeInstagramToken(shortLivedToken: \$shortLivedToken) {
            success
            error
            longLivedToken
            expiresIn
          }
        }
      """;

      final MutationOptions options = MutationOptions(
        document: gql(exchangeMutation),
        variables: {
          'shortLivedToken': shortLivedToken,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to exchange token',
        );
      }

      final responseBody = result.data?['exchangeInstagramToken'];
      if (responseBody != null && responseBody['success'] == true) {
        return responseBody['longLivedToken'];
      } else {
        throw ServerFailure(responseBody?['error'] ?? 'Token exchange failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to exchange Instagram token: ${e.toString()}');
    }
  }

  @override
  Future<void> _subscribeToWebhooks(String pageId, String pageAccessToken) async {
    try {
      await http.post(
        Uri.parse(
            'https://graph.facebook.com/v20.0/$pageId/subscribed_apps?subscribed_fields=messages,messaging_postbacks,message_reads,messaging_payments,message_deliveries,message_echoes,messaging_checkout_updates,standby,messaging_handovers,message_reactions,feed,inbox_labels,messaging_feedback&access_token=$pageAccessToken'
        ),
      );
    } catch (e) {
      debugPrint('Warning: Webhook subscription failed for $pageId: $e');
    }
  }
  
  @override
  Future<Map<String, dynamic>> getUserProfile(String accessToken) async {
    try {
      final response = await http.get(Uri.parse('https://graph.facebook.com/me?access_token=${Uri.encodeComponent(accessToken)}&fields=id,name,email,picture.width(640).height(640)'));
      if(response.statusCode == 200) return jsonDecode(response.body);
      throw const ServerFailure('Failed to get profile');
    } catch(e) { throw ServerFailure(e.toString()); }
  }
  
  @override
  Future<void> revokeInstagramAccess() async {
    await FacebookAuth.instance.logOut();
  }

  @override
  Future<Map<String, dynamic>> checkOAuthStatus(String accessToken) async {
    try {
      const String clientId = AppConstants.facebookAppId;
      final String redirectUri = _redirectUri;

      final uri = Uri.parse('https://www.facebook.com/x/oauth/status').replace(
        queryParameters: {
          'client_id': clientId,
          'input_token': accessToken,
          'origin': '1',
          'redirect_uri': redirectUri,
          'sdk': 'joey',
          'wants_cookie_data': 'true',
        },
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        if (response.body.isEmpty || response.body.trim().isEmpty) {
          return {};
        }
        return jsonDecode(response.body);
      } else {
         return {};
      }
    } catch (e) {
      return {};
    }
  }

  @override
  Future<Map<String, dynamic>> getAccountAccessToken(String accountId, String userAccessToken) async {
    try {
      final response = await http.get(
        Uri.parse('https://graph.facebook.com/v20.0/$accountId?fields=access_token&access_token=$userAccessToken'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'access_token': data['access_token'] ?? userAccessToken,
          'account_id': accountId,
        };
      } else {
        final errorData = jsonDecode(response.body);
        throw ServerFailure('Failed to get account access token: ${errorData['error']?['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get account access token: ${e.toString()}');
    }
  }

  @override
  Future<List<InstagramPageModel>> getConnectedAccountsFromBackend() async {
    try {
      const String getConnectedAccountsQuery = """
        query GetConnectedInstagramAccounts {
          getConnectedInstagramAccounts {
            success
            error
            data {
              accountId
              accountName
              accountAccessToken
              isConnected
              picture
              username
              __typename
            }
            __typename
          }
        }
      """;

      final QueryOptions options = QueryOptions(
        document: gql(getConnectedAccountsQuery),
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to fetch connected accounts',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getConnectedInstagramAccounts'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == false) {
        throw ServerFailure(responseData['error'] ?? 'Failed to fetch connected accounts');
      }

      final List<dynamic> accountsData = responseData['data'] ?? [];

      return accountsData.map((accountJson) {
        final accountId = accountJson['accountId']?.toString() ?? accountJson['id']?.toString() ?? '';
        final accountName = accountJson['accountName']?.toString() ?? accountJson['name']?.toString() ?? '';
        final accessToken = accountJson['accountAccessToken']?.toString() ?? accountJson['accesstoken']?.toString();
        final isConnected = accountJson['isConnected'] == true || accountJson['isConnected'] == 1;
        final picture = accountJson['picture']?.toString();
        final username = accountJson['username']?.toString();

        return InstagramPageModel(
          id: accountId,
          name: accountName,
          accessToken: accessToken,
          isConnected: isConnected,
          picture: picture,

        );
      }).toList();
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to fetch connected accounts from backend: ${e.toString()}');
    }
  }

  @override
  Future<List<InstagramPageModel>> getAllAccounts(String mainSuperAdminId, String source, {bool? onlySelected}) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String getAllAccountsQuery = """
        query getAllAccounts(\$mainSuperAdminId: ID!, \$source: String!, \$onlySelected: Boolean) {
          getAllPages(
            mainSuperAdminId: \$mainSuperAdminId
            source: \$source
            onlySelected: \$onlySelected
          ) {
            success
            error
            result {
              id
              name
              pageId
              accesstoken
              picture
              isSelected
              email
              disabled
              __typename
            }
            __typename
          }
        }
      """;

      final mainSuperAdminIdInt = int.tryParse(mainSuperAdminId);
      if (mainSuperAdminIdInt == null) {
        throw ServerFailure('Invalid mainSuperAdminId format: $mainSuperAdminId');
      }

      final QueryOptions options = QueryOptions(
        document: gql(getAllAccountsQuery),
        variables: {
          'mainSuperAdminId': mainSuperAdminIdInt,
          'source': source,
          if (onlySelected != null) 'onlySelected': onlySelected,
        },
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : result.exception?.linkException?.toString() ?? 'Failed to get all accounts';
        throw ServerFailure('Failed to get all accounts: $errorMessage');
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }
      
      final responseData = result.data?['getAllPages'];

      if (responseData == null) throw const ServerFailure('Invalid response format: getAllPages field not found');

      if (responseData['success'] != 1 && responseData['success'] != true) {
        final errorMsg = responseData['error']?.toString() ?? 'Failed to get all accounts';
        throw ServerFailure(errorMsg);
      }

      final resultData = responseData['result'];
      List<dynamic> accountsData = [];
      if (resultData is List) {
        accountsData = resultData;
      } else if (resultData != null) {
        try {
          if (resultData is String && resultData.isNotEmpty) {
            final decoded = jsonDecode(resultData);
            if (decoded is List) accountsData = decoded;
          }
        } catch (e) {
          accountsData = [];
        }
      }

      final validAccounts = accountsData.map((accountJson) {
        if (accountJson is! Map<String, dynamic>) return null;

        final accountId = accountJson['pageId']?.toString() ?? accountJson['id']?.toString() ?? '';
        if (accountId.isEmpty) return null;

        final accountName = accountJson['name']?.toString() ?? '';
        final accessToken = accountJson['accesstoken']?.toString();
        final isSelected = accountJson['isSelected'] == true || accountJson['isSelected'] == 1;
        final picture = accountJson['picture']?.toString();

        return InstagramPageModel(
          id: accountId,
          name: accountName,
          accessToken: accessToken,
          isConnected: isSelected,
          picture: picture,

        );
      }).where((account) => account != null).cast<InstagramPageModel>().toList();

      return validAccounts;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get all accounts: ${e.toString()}');
    }
  }

  @override
  Future<bool> addAccounts(List<Map<String, dynamic>> accounts) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String addAccountsMutation = """
        mutation addPages(\$input: [pages_insertion_data!]) {
          addpages(input: \$input) {
            success
            error
            __typename
          }
        }
      """;

      final MutationOptions options = MutationOptions(
        document: gql(addAccountsMutation),
        variables: {
          'input': accounts,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to add accounts',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['addpages'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        return true;
      } else {
        throw ServerFailure(responseData['error'] ?? 'Failed to add accounts');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to add accounts: ${e.toString()}');
    }
  }

  @override
  Future<bool> connectAccount(String accountId) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String connectAccountMutation = """
        mutation connectPage(\$pageId: String!) {
          connectPage(pageId: \$pageId) {
            success
            error
            result
            __typename
          }
        }
      """;

      final MutationOptions options = MutationOptions(
        document: gql(connectAccountMutation),
        variables: {
          'pageId': accountId,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to connect account',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['connectPage'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        return true;
      } else {
        throw ServerFailure(responseData['error'] ?? 'Failed to connect account');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to connect account: ${e.toString()}');
    }
  }

  @override
  Future<bool> disconnectAccount(String accountId) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String disconnectAccountMutation = """
        mutation disconnectPage(\$pageId: String!) {
          disconnectPage(pageId: \$pageId) {
            success
            error
            result
            __typename
          }
        }
      """;

      final MutationOptions options = MutationOptions(
        document: gql(disconnectAccountMutation),
        variables: {
          'pageId': accountId,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to disconnect account',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['disconnectPage'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        return true;
      } else {
        throw ServerFailure(responseData['error'] ?? 'Failed to disconnect account');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to disconnect account: ${e.toString()}');
    }
  }

  @override
  Future<bool> deleteAccount(String accountId) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String deleteAccountMutation = """
        mutation deletepage(\$pageId: String!) {
          deletepage(pageId: \$pageId) {
            success
            error
            __typename
          }
        }
      """;

      final MutationOptions options = MutationOptions(
        document: gql(deleteAccountMutation),
        variables: {
          'pageId': accountId,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to delete account',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['deletepage'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        return true;
      } else {
        throw ServerFailure(responseData['error'] ?? 'Failed to delete account');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to delete account: ${e.toString()}');
    }
  }
}