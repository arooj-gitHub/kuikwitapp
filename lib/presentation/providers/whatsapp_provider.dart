// lib/presentation/providers/whatsapp_provider.dart

import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;
import 'package:kuikwit/data/models/facebook_page_model.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helper_functions.dart';
import '../../data/datasources/facebook_remote_datasource.dart';
import '../../core/services/fcm_sender_service.dart';

class WhatsAppProvider extends ChangeNotifier { final FacebookRemoteDataSource _dataSource;
bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<FacebookPageModel> _pages = [];
  List<FacebookPageModel> get pages => _pages;

  Map<String, dynamic>? _facebookUserProfile;
  Map<String, dynamic>? get facebookUserProfile => _facebookUserProfile;

  // Matches React whatsappDetailFunc.tsx: const generalEndPoint = "https://graph.facebook.com/v23.0/";
  static const String _graphBaseUrl = 'https://graph.facebook.com/v23.0';
WhatsAppProvider({required FacebookRemoteDataSource dataSource}) : _dataSource = dataSource;
  // ================= 1. AUTH & SIGNUP (Embedded Signup) =================

  Future<void> launchWhatsAppSignup(
      BuildContext context, int adminId) async {
    // ─── Build the OAuth URL matching React's FB.login() params ─────────────
    // React: window.FB.login(cb, { config_id, response_type: 'code',
    //         override_default_response_type: true,
    //         extras: { feature, sessionInfoVersion: 3 } })
    final String authUrl = Uri.https("www.facebook.com", "/dialog/oauth", {
      "client_id": AppConstants.whatsappAppId,   // Dev App ID: 182095643716855
      "redirect_uri": AppConstants.whatsappRedirectUri,
      "response_type": "code",
      "config_id": AppConstants.whatsappConfigId, // WHATSAPP_CONFIG_ID: 1363743121881761
      "override_default_response_type": "true",
      "extras": jsonEncode({
        "feature": "whatsapp_embedded_signup",
        "sessionInfoVersion": 3,
      }),
    }).toString();

    // Session data captured from WA_EMBEDDED_SIGNUP postMessage
    String? capturedCode;
    String? capturedWabaId;
    String? capturedPhoneId;
    bool isDone = false;

    // JavaScript bridge to intercept postMessages from Facebook
    // React listens for: event.data (WA_EMBEDDED_SIGNUP / FINISH event)
    // In WebView, we inject a script that relays these messages via the JavaScriptChannel
    const String jsInjection = '''
      (function() {
        var originalOnMessage = window.onmessage;
        window.addEventListener('message', function(event) {
          if (event.origin === 'https://www.facebook.com' || event.origin === 'https://web.facebook.com') {
            try {
              WASignup.postMessage(event.data);
            } catch(e) {}
          }
        });
      })();
    ''';

    late final WebViewController controller;
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(
          "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1")
      ..addJavaScriptChannel(
        'WASignup',
        onMessageReceived: (JavaScriptMessage message) {
          try {
            final data = jsonDecode(message.message) as Map<String, dynamic>;
            if (data['type'] == 'WA_EMBEDDED_SIGNUP') {
              if (data['event'] == 'FINISH') {
                final sessionData = data['data'] as Map<String, dynamic>?;
                if (sessionData != null) {
                  capturedWabaId = sessionData['waba_id']?.toString();
                  capturedPhoneId = sessionData['phone_number_id']?.toString();
                  debugPrint('✅ WA Session: wabaId=$capturedWabaId, phoneId=$capturedPhoneId');
                  // If we already have the code, proceed
                  if (capturedCode != null && capturedWabaId != null && capturedPhoneId != null && !isDone) {
                    isDone = true;
                    if (context.mounted) Navigator.pop(context);
                    _processSignupSession(capturedCode!, capturedWabaId!, capturedPhoneId!, adminId);
                  }
                }
              } else if (data['event'] == 'ERROR') {
                final errMsg = (data['data'] as Map?)?['error_message'] ?? 'WhatsApp setup error';
                debugPrint('❌ WA Signup Error: $errMsg');
              } else if (data['event'] == 'CANCEL') {
                debugPrint('⚠️ WA Signup cancelled at: ${(data['data'] as Map?)?["current_step"]}');
              }
            }
          } catch (_) {}
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) async {
            await controller.runJavaScript(jsInjection);
          },
          onNavigationRequest: (request) {
            final url = request.url;
            // Capture code from redirect URI
            if (url.contains(AppConstants.whatsappRedirectUri) ||
                url.contains("code=")) {
              String cleanUrl = url.split('#')[0].split('?_=_')[0];
              final uri = Uri.parse(cleanUrl);
              String? code = uri.queryParameters['code'];
              if (code != null) {
                code = code.split('?')[0].split('#')[0];
                capturedCode = code;
                debugPrint('✅ Captured OAuth code');
                // If we already have waba/phone from postMessage, proceed
                if (capturedWabaId != null && capturedPhoneId != null && !isDone) {
                  isDone = true;
                  if (context.mounted) Navigator.pop(context);
                  _processSignupSession(capturedCode!, capturedWabaId!, capturedPhoneId!, adminId);
                } else {
                  // Fallback: if no postMessage data, fall back to code-only flow
                  Future.delayed(const Duration(seconds: 2), () {
                    if (!isDone) {
                      isDone = true;
                      if (context.mounted) Navigator.pop(context);
                      _processSignupWithCodeOnly(capturedCode!, adminId);
                    }
                  });
                }
              }
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(authUrl));

    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text("WhatsApp Business Setup"),
            backgroundColor: const Color(0xFF25D366),
            foregroundColor: Colors.white,
          ),
          body: WebViewWidget(controller: controller),
        ),
      );
    }
  }
  // ================= 2. THE HANDSHAKE (React index.tsx logic) =================
// lib/presentation/providers/whatsapp_provider.dart

  Future<void> _processSignupWithCodeOnly(String code, int adminId) async {
    try {
      _setInitialLoading(true);
      debugPrint("🔄 Step 1: Exchanging code for token...");

      final tokenData = await _getMetaToken(code);
      final accessToken = tokenData['access_token'];

      // 🔥 STEP 2: Use the debug_token to find the WABA ID (Required for SYSTEM_USER tokens)
      debugPrint("🔄 Step 2: Extracting WABA ID from granular scopes...");
      final debugUrl =
          'https://graph.facebook.com/debug_token?input_token=$accessToken&access_token=${AppConstants.whatsappAppId}|${AppConstants.whatsappAppSecret}';
      final debugResp = await http.get(Uri.parse(debugUrl));
      final debugData = jsonDecode(debugResp.body);

      // Extract the target_id from the whatsapp_business_management scope
      final List<dynamic> granularScopes =
          debugData['data']['granular_scopes'] ?? [];
      String? wabaId;

      for (var scopeObj in granularScopes) {
        if (scopeObj['scope'] == 'whatsapp_business_management') {
          wabaId = (scopeObj['target_ids'] as List?)?.first?.toString();
          break;
        }
      }

      if (wabaId == null) {
        throw "Could not find a WhatsApp ID in the token's granular scopes.";
      }

      debugPrint("✅ Found WABA ID from Scopes: $wabaId");

      // 🔥 STEP 3: Fetch WABA Details and Phone Numbers directly via the WABA ID
      final wabaUrl =
          '$_graphBaseUrl/$wabaId?fields=id,name,phone_numbers{id,display_phone_number,verified_name,status}&access_token=$accessToken';
      final wabaResp = await http.get(Uri.parse(wabaUrl));
      final wabaData = jsonDecode(wabaResp.body);

      final phoneNumbers = wabaData['phone_numbers']?['data'] as List?;
      if (phoneNumbers == null || phoneNumbers.isEmpty) {
        throw "WABA Found ($wabaId), but no phone numbers are linked to it.";
      }

      // Capture the first phone number
      final phone = phoneNumbers[0];
      final String phoneId = phone['id'];

      // 4. Detailed Handshake (fetching picture etc.)
      final profile = await _getWhatsAppBusinessProfile(phoneId, accessToken);
      String picture = (profile['data'] as List).isNotEmpty
          ? profile['data'][0]['profile_picture_url'] ?? ""
          : "";

      // 5. Automatic Registration (Handshake)
      if (phone['status'] != "CONNECTED" &&
          !phone['display_phone_number'].toString().startsWith("1555")) {
        debugPrint("🔄 Registering number with Meta...");
        await _subscribeWaba(wabaId, accessToken);
        await _registerPhone(phoneId, accessToken,
            (100000 + Random().nextInt(900000)).toString());
      }

      // 🔥 STEP 6: SYNC TO BACKEND (The addPage API)
      // mirrored perfectly from your React index.tsx waNewPhoneNumberRecord
      final record = {
        'pageId': phoneId,
        'name': phone['verified_name'] ?? wabaData['name'],
        'picture': picture,
        'mainSuperAdminId': adminId.toString(), 
        'accesstoken': accessToken,
        'source': "whatsapp",
        'email': "user@example.com", // You can fetch profile via /me if needed
        'metaId': debugData['data']['user_id'],
        'wa_number': phone['display_phone_number'],
        'waba_name': wabaData['name'],
        'waba_id': wabaId,
      };

      debugPrint("🚀 Executing Add Page API with Record: $record");

      final bool success = await _dataSource.addPages([record]);

      if (success) {
        debugPrint("✅ WhatsApp Linked Successfully via DataSource!");
        await FcmSenderService().sendNotification(
          title: 'WhatsApp Page Added',
          body: 'A WhatsApp page was added successfully.',
        );
        await fetchPages(adminId);
      } else {
        debugPrint("❌ Backend Sync Failed");
      }
    } catch (e) {
      debugPrint("❌ Setup Process Failed: $e");
    } finally {
      _setInitialLoading(false);
    }
  }

  // ================= 2. PAGE MANAGEMENT (GraphQL Sync) =================

  /// Connect a page (Switch it ON)
  Future<void> connectPage(String pageId) async {
    try {
      _setInitialLoading(true);
      final response = await _graphqlMutation(
        "mutation connectPage(\$pageId: String!) { connectPage(pageId: \$pageId) { success error } }",
        {"pageId": pageId},
      );
      if (response['data']['connectPage']['success'] == true) {
        final index = _pages.indexWhere((e) => e.id == pageId);
        if (index != -1)
          _pages[index] = _pages[index].copyWith(isSelected: true);
        await FcmSenderService().sendNotification(
          title: 'WhatsApp Page Connected',
          body: 'WhatsApp page $pageId was connected successfully.',
        );
        notifyListeners();
      }
    } finally {
      _setInitialLoading(false);
    }
  }

  /// Disconnect a page (Switch it OFF)
  Future<void> disconnectPage(String pageId) async {
    try {
      _setInitialLoading(true);
      final response = await _graphqlMutation(
        "mutation disconnectPage(\$pageId: String!) { disconnectPage(pageId: \$pageId) { success error } }",
        {"pageId": pageId},
      );
      if (response['data']['disconnectPage']['success'] == true) {
        final index = _pages.indexWhere((e) => e.id == pageId);
        if (index != -1)
          _pages[index] = _pages[index].copyWith(isSelected: false);
        await FcmSenderService().sendNotification(
          title: 'WhatsApp Page Disconnected',
          body: 'WhatsApp page $pageId was disconnected.',
        );
        notifyListeners();
      }
    } finally {
      _setInitialLoading(false);
    }
  }

  /// Delete a page entirely
  Future<void> deletePage(String pageId) async {
    try {
      _setInitialLoading(true);
      final response = await _graphqlMutation(
        "mutation deletepage(\$pageId: String!) { deletepage(pageId: \$pageId) { success error } }",
        {"pageId": pageId},
      );
      if (response['data']['deletepage']['success'] == true) {
        _pages.removeWhere((e) => e.id == pageId);
        await FcmSenderService().sendNotification(
          title: 'WhatsApp Page Deleted',
          body: 'WhatsApp page $pageId was deleted successfully.',
        );
        notifyListeners();
      }
    } finally {
      _setInitialLoading(false);
    }
  }

  // ================= 3. FETCHING & UTILITIES =================
// lib/presentation/providers/whatsapp_provider.dart

Future<void> fetchPages(int mainSuperAdminId) async {
  try {
    _setInitialLoading(true);

    // We pass the ID and source to the pre-built method in your DataSource

    _pages = await _dataSource.getAllPages(
      mainSuperAdminId.toString(),
      "whatsapp",
      onlySelected: false,
    );
    debugPrint("✅ Data Source fetched ${_pages.length} pages.");
    notifyListeners();
  } catch (e) {
    debugPrint("❌ Fetching failed: $e");
    _pages = [];
    notifyListeners();
  } finally {
    _setInitialLoading(false);
  }
}




  Future<void> sendTestMessage(
      String phoneId, String token, String to, String text) async {
    await http.post(
      Uri.parse('$_graphBaseUrl/$phoneId/messages'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      },
      body: jsonEncode({
        "messaging_product": "whatsapp",
        "to": to,
        "type": "text",
        "text": {"body": text}
      }),
    );
    await FcmSenderService().sendNotification(
      title: 'WhatsApp Message Sent',
      body: 'Message sent to $to',
    );
  }

  // ================= 4. INTERNAL HANDSHAKE (index.tsx Logic) =================

  Future<void> _processSignupSession(String code, String wabaId, String phoneId,
      int mainSuperAdminId) async {
    final tokenData = await _getMetaToken(code);
    final accessToken = tokenData['access_token'];
    _facebookUserProfile ??= await _getMetaUserData(accessToken);

    final waba = await _getWabaDetails(wabaId, accessToken);
    final phone = await _getPhoneNumberDetails(phoneId, accessToken);
    final profile = await _getWhatsAppBusinessProfile(phoneId, accessToken);
    String picture = (profile['data'] as List).isNotEmpty
        ? profile['data'][0]['profile_picture_url'] ?? ""
        : "";

    // Automatic registration if needed
    if (phone['code_verification_status'] != "VERIFIED" &&
        !phone['display_phone_number'].startsWith("1555")) {
      final pin = (100000 + Random().nextInt(900000)).toString();
      await _subscribeWaba(wabaId, accessToken);
      await _registerPhone(phoneId, accessToken, pin);
    }

    final record = {
      'waba_id': wabaId,
      'waba_name': waba['name'],
      'wa_number': phone['display_phone_number'],
      'name': phone['verified_name'],
      'pageId': phoneId,
      'accesstoken': accessToken,
      'picture': picture,
      'mainSuperAdminId': mainSuperAdminId,
      'source': "whatsapp",
      'email': _facebookUserProfile!['email'],
      'metaId': _facebookUserProfile!['id'],
    };

    await _graphqlMutation(
      "mutation addPages(\$input: [pages_insertion_data!]) { addpages(input: \$input) { success error } }",
      {
        "input": [record]
      },
    );
    await fetchPages(mainSuperAdminId);
  }

  // ================= 5. PRIVATE META & GRAPHQL WRAPPERS =================

  Future<Map<String, dynamic>> _getMetaToken(String code) async {
    final url = '$_graphBaseUrl/oauth/access_token?'
        'client_id=${AppConstants.whatsappAppId}&'
        'client_secret=${AppConstants.whatsappAppSecret}&'
        'redirect_uri=${Uri.encodeComponent(AppConstants.whatsappRedirectUri)}&' // 🔥 REQUIRED by Meta
        'code=$code';

    final resp = await http.get(Uri.parse(url));
    final data = jsonDecode(resp.body);
    if (data['error'] != null) {
      throw Exception("Meta Token Error: ${data['error']['message']}");
    }

    return data;
  }

  Future<Map<String, dynamic>> _getMetaUserData(String token) async {
    final resp = await http.get(Uri.parse(
        '$_graphBaseUrl/me?access_token=$token&fields=id,name,email,picture.width(640).height(640)'));
    return jsonDecode(resp.body);
  }

  Future<Map<String, dynamic>> _getWabaDetails(String id, String tkn) async {
    final resp = await http.get(Uri.parse(
        '$_graphBaseUrl/$id?fields=name,status,business_verification_status&access_token=$tkn'));
    return jsonDecode(resp.body);
  }

  Future<Map<String, dynamic>> _getPhoneNumberDetails(
      String id, String tkn) async {
    final resp = await http.get(Uri.parse(
        '$_graphBaseUrl/$id?fields=verified_name,display_phone_number,status,code_verification_status&access_token=$tkn'));
    return jsonDecode(resp.body);
  }

  Future<Map<String, dynamic>> _getWhatsAppBusinessProfile(
      String id, String tkn) async {
    final resp = await http.get(
        Uri.parse('$_graphBaseUrl/$id/whatsapp_business_profile'),
        headers: {'Authorization': 'Bearer $tkn'});
    return jsonDecode(resp.body);
  }

  Future<void> _subscribeWaba(String id, String tkn) async {
    await http.post(Uri.parse('$_graphBaseUrl/$id/subscribed_apps'),
        headers: {'Authorization': 'Bearer $tkn'});
  }

  Future<void> _registerPhone(String id, String tkn, String pin) async {
    await http.post(Uri.parse('$_graphBaseUrl/$id/register'),
        headers: {
          'Authorization': 'Bearer $tkn',
          'Content-Type': 'application/json'
        },
        body: jsonEncode({
          "messaging_product": "whatsapp",
          "pin": pin,
          "verification_method": "SMS"
        }));
  }

  // --- GraphQL Utility ---
  Future<Map<String, dynamic>> _graphqlMutation(
      String query, Map<String, dynamic> vars) async {
    final token = await HelperFunctions.getAccessToken();
    final resp = await http.post(Uri.parse(AppConstants.graphQLEndpoint),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"query": query, "variables": vars}));
    return jsonDecode(resp.body);
  }

  Future<Map<String, dynamic>> _graphqlQuery(
      String query, Map<String, dynamic> vars) async { final token = await HelperFunctions.getAccessToken();print(token);
    final resp = await http.post(Uri.parse(AppConstants.graphQLEndpoint),
        headers: {"Content-Type": "application/json", "Authorization": "Bearer $token"},
        body: jsonEncode({"query": query, "variables": vars}));
    return jsonDecode(resp.body);
  }

  void _setInitialLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void logoutFacebook() {
    _facebookUserProfile = null;
    notifyListeners();
  }
}
