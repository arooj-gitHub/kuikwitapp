import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/usecases/usecase.dart';
import '../../core/utils/helper_functions.dart';
import '../../domain/entities/instagram_page.dart';
import '../../domain/repositories/instagram_repository.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/usecases/instagram/authenticate_with_instagram.dart';
import '../../domain/usecases/instagram/connect_instagram_account.dart';
import '../../domain/usecases/instagram/get_instagram_accounts.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/fcm_sender_service.dart';

class InstagramProvider extends ChangeNotifier {
  final GetInstagramAccounts getInstagramAccounts;
  final ConnectInstagramAccount connectInstagramAccount;
  final AuthenticateWithInstagram authenticateWithInstagram;
  final InstagramRepository instagramRepository;
  final NotificationRepository notificationRepository;

  InstagramProvider({
    required this.getInstagramAccounts,
    required this.connectInstagramAccount,
    required this.authenticateWithInstagram,
    required this.instagramRepository,
    required this.notificationRepository,
  });

  List<InstagramPage> _accounts = [];
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _accessToken;
  Map<String, dynamic>? _userProfile;

  List<InstagramPage> get accounts => _accounts;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  Map<String, dynamic>? get userProfile => _userProfile;

  List<InstagramPage> _pendingAccounts = [];
  bool _isSyncing = false;
  
  List<InstagramPage> get pendingAccounts => _pendingAccounts;
  bool get isSyncing => _isSyncing;

  // ---------------------------------------------------------------------------
  // 1. MAIN ENTRY POINT: Load accounts from Backend
  // ---------------------------------------------------------------------------
  Future<void> loadAllAccounts() async {
    _setInitialLoading(true);
    try {
      final userData = await HelperFunctions.getUserData();
      if (userData == null) throw Exception("User not logged in");

      final mainSuperAdminId = userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString();
      if (mainSuperAdminId == null) throw Exception("Could not find Main Super Admin ID");

      // Load local token to maintain "Authenticated" state
      if (_accessToken == null) {
        final tokenResult = await instagramRepository.getInstagramAccessToken();
        tokenResult.fold(
                (l) => null,
                (token) {
              if (token != null) {
                _accessToken = token;
                _isAuthenticated = true;
                // Silently refresh profile
                instagramRepository.getUserProfile(_accessToken!).then((result) {
                  result.fold((_) => null, (p) {
                    _userProfile = p;
                    notifyListeners();
                  });
                });
              }
            }
        );
      }

      // Load Connected Accounts from Backend (Source: instagram)
      final result = await instagramRepository.getAllAccounts(mainSuperAdminId, 'instagram');
      result.fold(
              (l) => debugPrint("Error loading accounts: $l"),
              (r) {
            _accounts = r;
            if(r.isNotEmpty) _isAuthenticated = true;
            notifyListeners();
          }
      );
    } catch (e) {
      debugPrint("Error in loadAllAccounts: $e");
    }
    _setInitialLoading(false);
  }

  // ---------------------------------------------------------------------------
  // 2. AUTHENTICATION FLOW (The "Connect" Button)
  // ---------------------------------------------------------------------------
  Future<void> authenticateWithInstagramAccount() async {
    _setInitialLoading(true);

    try {
      // Step 1 & 2: Initiate OAuth and Capture Short-Lived Token
      final result = await authenticateWithInstagram(const NoParams());

      await result.fold(
        (failure) async {
          _showToast(failure.toString(), isError: true);
        },
        (shortLivedToken) async {
          await _processInstagramShortLivedToken(shortLivedToken);
        },
      );
    } catch (e) {
      debugPrint("Error in authenticateWithInstagramAccount: $e");
      _showToast('Login failed: $e', isError: true);
    } finally {
      _setInitialLoading(false);
    }
  }

  /// After Facebook/Instagram OAuth WebView login:
  /// 1. Exchange short-lived token for long-lived token
  /// 2. Fetch user profile
  /// 3. Fetch all FB pages that have Instagram business accounts linked
  /// 4. Store them as pendingAccounts for the user to select from
  /// Returns the list of found pages (empty if none found).
  Future<List<InstagramPage>> handleInstagramWebViewSuccess(String shortLivedToken) async {
    _setInitialLoading(true);
    try {
      return await _fetchPagesForSelection(shortLivedToken);
    } catch (e) {
      debugPrint("Error handling Instagram WebView success: $e");
      _showToast('Unexpected error during login: $e', isError: true);
      return [];
    } finally {
      _setInitialLoading(false);
    }
  }

  /// Step 1-3: Exchange token, fetch profile, fetch Instagram pages.
  /// Stores found pages in [_pendingAccounts] and returns them.
  /// Mirrors the React web flow exactly:
  ///   1. Exchange short-lived token → long-lived token (via backend)
  ///   2. Use long-lived token for /me/accounts Graph API
  ///   3. Auto-add all pages that have instagram_business_account
  Future<List<InstagramPage>> _fetchPagesForSelection(String shortLivedToken) async {
    // Safety check — we only accept official Facebook tokens (start with 'EA').
    // The React web app's internal session tokens start with 'AY' and will
    // always return a 400 Malformed Token error from the Graph API.
    if (!shortLivedToken.startsWith('EA')) {
      debugPrint('❌ [Instagram] Rejected token — not a Facebook token (prefix: ${shortLivedToken.substring(0, shortLivedToken.length.clamp(0, 6))})');
      _showToast('Authentication failed. Please try logging in again.', isError: true);
      return [];
    }

    debugPrint('✅ [Instagram] Accepted token prefix: ${shortLivedToken.substring(0, 10)}...');

    // Step 1: Exchange short-lived → long-lived via backend (mirrors React exactly)
    String activeToken = shortLivedToken; // default fallback
    final exchangeResult = await instagramRepository.exchangeInstagramToken(shortLivedToken);
    exchangeResult.fold(
      (failure) {
        debugPrint('⚠️ Token exchange failed (using short-lived fallback): $failure');
        // Continue with short-lived token — same behavior as React's catch block
      },
      (longLivedToken) {
        debugPrint('✅ Long-lived token obtained from backend');
        // Only use it if it looks like a valid Meta token
        if (longLivedToken.startsWith('EA')) {
          activeToken = longLivedToken;
        } else {
          debugPrint('⚠️ Backend returned non-EA token ($longLivedToken), using short-lived fallback');
        }
      },
    );

    // Save the valid Meta token
    _accessToken = activeToken;
    _isAuthenticated = true;
    await instagramRepository.saveInstagramAccessToken(activeToken);

    // Step 2: Fetch User Profile (same as React's fetchData step 1)
    final profileResult = await instagramRepository.getUserProfile(activeToken);
    profileResult.fold(
      (l) => debugPrint('Profile load error: $l'),
      (p) => _userProfile = p,
    );
    notifyListeners();

    // Step 3: Fetch FB pages with linked Instagram Business Accounts
    // Pass the active token DIRECTLY — bypass local storage to avoid stale tokens.
    final accountsResult = await instagramRepository.getInstagramAccountsWithToken(activeToken);

    return accountsResult.fold(
      (failure) {
        _showToast('Failed to fetch Instagram accounts: $failure', isError: true);
        return <InstagramPage>[];
      },
      (remoteAccounts) {
        if (remoteAccounts.isNotEmpty) {
          _pendingAccounts = remoteAccounts;
          notifyListeners();
          return remoteAccounts;
        } else {
          _showToast(
            'No Instagram Business Accounts found.\nMake sure your Instagram is a Professional account linked to a Facebook Page.',
            isError: true,
          );
          return <InstagramPage>[];
        }
      },
    );
  }

  /// Syncs ALL pages automatically (used by the deep-link / native auth path).
  Future<void> _processInstagramShortLivedToken(String shortLivedToken) async {
    try {
      final pages = await _fetchPagesForSelection(shortLivedToken);
      if (pages.isNotEmpty) {
        await _syncAccountsToBackend(pages);
        _showToast('${pages.length} page(s) associated successfully!', isError: false);
      }
      // Refresh backend list
      await loadAllAccounts();
    } catch (e) {
      rethrow;
    }
  }

  /// Public entry point called from the WebView screen after login.
  /// Mirrors the React web app's [fetchData] function exactly:
  ///   1. Exchange short-lived token → long-lived token
  ///   2. GET /me/accounts for pages with instagram_business_account
  ///   3. Auto-add ALL found pages (addPages mutation)
  ///   4. Refresh the management screen list
  Future<void> autoSyncInstagramPages(String shortLivedToken) async {
    _isLoading = true;
    notifyListeners();

    try {
      final pages = await _fetchPagesForSelection(shortLivedToken);
      if (pages.isNotEmpty) {
        await _syncAccountsToBackend(pages);
        _showToast('${pages.length} Instagram page(s) synced to backend!', isError: false);
      }
      // Always refresh the list so the screen shows the latest data.
      // Keep _isLoading = true during the entire operation so we don't
      // flash an empty state between the sync and the backend refresh.
      await loadAllAccounts();
    } catch (e) {
      debugPrint('❌ [autoSyncInstagramPages] Error: $e');
      _showToast('Failed to sync Instagram pages: $e', isError: true);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> getInstagramAuthUrl() async {
    final result = await instagramRepository.getInstagramAuthUrl();
    return result.fold(
      (failure) {
        debugPrint('Error getting Instagram auth URL: $failure');
        return null;
      },
      (url) => url,
    );
  }

  /// Clears the pending accounts list (e.g. when user cancels the selection dialog).
  void clearPendingAccounts() {
    _pendingAccounts.clear();
    notifyListeners();
  }

  Future<void> syncSelectedAccounts(List<String> accountIds) async {
    final selectedAccounts = _pendingAccounts.where((a) => accountIds.contains(a.id)).toList();
    if (selectedAccounts.isEmpty) return;

    _isSyncing = true;
    notifyListeners();

    try {
      await _syncAccountsToBackend(selectedAccounts);
      _pendingAccounts.clear();
      _showToast('${selectedAccounts.length} page(s) associated successfully!', isError: false);
      await loadAllAccounts();
    } catch (e) {
      debugPrint('Error syncing selected accounts: $e');
      _showToast('Failed to sync selected accounts', isError: true);
    }
    
    _isSyncing = false;
    notifyListeners();
  }

  Future<void> _syncAccountsToBackend(List<InstagramPage> accounts) async {
    final userData = await HelperFunctions.getUserData();
    if (userData == null) return;

    final mainSuperAdminIdStr = userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString() ?? '0';
    final mainSuperAdminId = int.tryParse(mainSuperAdminIdStr) ?? 0;

    // Use user profile data (matching React's metaId and email)
    final email = _userProfile?['email']?.toString() ?? userData['email']?.toString() ?? '';
    final metaId = _userProfile?['id']?.toString() ?? userData['id']?.toString() ?? '';

    List<Map<String, dynamic>> payload = [];

    for(final acc in accounts) {
      if(acc.accessToken == null) continue;

      // Matching React addedPageObjectValue structure
      payload.add({
        'name': acc.name,
        'pageId': acc.id,               // Instagram Business ID
        'accesstoken': acc.accessToken, // Page Token (for messaging)
        'email': email,
        'mainSuperAdminId': mainSuperAdminId,
        'metaId': metaId,               // Facebook User ID
        'picture': acc.picture ?? '',
        'source': 'instagram',
      });
    }

    if(payload.isNotEmpty) {
      final addResult = await instagramRepository.addAccounts(payload);
      await addResult.fold(
              (l) async => debugPrint('❌ [_syncAccountsToBackend] Failed: $l'),
              (success) async {
            if (success) {
              try {
                // Notifications similar to web/backend sync completion
                if (mainSuperAdminId != 0) {
                  await notificationRepository.sendNotification(
                    userId: mainSuperAdminId.toString(),
                    title: 'Instagram Pages Associated',
                    body: '${payload.length} Instagram page(s) were associated successfully.',
                    data: {
                      'type': 'instagram_pages_associated',
                    },
                  );
                }

                // Local and Push Notifications
                NotificationService().showLocalNotification(
                  title: 'Instagram Pages Associated',
                  body: '${payload.length} Instagram page(s) were associated successfully.',
                  payload: {'type': 'instagram_pages_associated'},
                );

                FcmSenderService().sendNotification(
                  title: 'Instagram Pages Associated',
                  body: '${payload.length} Instagram page(s) were associated successfully.',
                );
              } catch (e) {
                debugPrint('⚠️ [InstagramProvider] Notification error: $e');
              }
            }
          }
      );
    }
  }

  // ---------------------------------------------------------------------------
  // 3. ACTIONS (Enable/Disable/Delete)
  // ---------------------------------------------------------------------------
  Future<void> toggleAccountConnection(String id, bool connect) async {
    _setInitialLoading(true);

    if (connect) {
      await instagramRepository.connectAccount(id);
    } else {
      await instagramRepository.disconnectAccount(id);
    }

    final action = connect ? 'Connected' : 'Disconnected';
    _showToast('Account $action successfully', isError: false);

    try {
      final userData = await HelperFunctions.getUserData();
      final mainSuperAdminId = userData?['mainSuperAdminId']?.toString() ?? userData?['id']?.toString();

      if (mainSuperAdminId != null) {
        await notificationRepository.sendNotification(
          userId: mainSuperAdminId,
          title: 'Instagram Account $action',
          body: 'An Instagram account was $action successfully.',
          data: {
            'type': 'instagram_account_${action.toLowerCase()}',
            'accountId': id,
          },
        );
      }

      NotificationService().showLocalNotification(
        title: 'Instagram Account $action',
        body: 'An Instagram account was $action successfully.',
        payload: {'type': 'instagram_account_${action.toLowerCase()}', 'accountId': id},
      );

      FcmSenderService().sendNotification(
        title: 'Instagram Account $action',
        body: 'An Instagram account was $action successfully.',
      );
    } catch (e) {
      debugPrint('⚠️ [InstagramProvider] Notification error: $e');
    }
    await loadAllAccounts();
    _setInitialLoading(false);
  }

  Future<void> deleteAccount(String id) async {
    _setInitialLoading(true);
    final deleteResult = await instagramRepository.deleteAccount(id);
    await deleteResult.fold(
            (l) async {
          _showToast('Delete failed: $l', isError: true);
        },
            (success) async {
          if (success) {
            _showToast('Account deleted successfully', isError: false);
            try {
              final userData = await HelperFunctions.getUserData();
              final mainSuperAdminId = userData?['mainSuperAdminId']?.toString() ?? userData?['id']?.toString();
              if (mainSuperAdminId != null) {
                await notificationRepository.sendNotification(
                  userId: mainSuperAdminId,
                  title: 'Instagram Account Deleted',
                  body: 'An Instagram account was deleted successfully.',
                  data: {
                    'type': 'instagram_account_deleted',
                    'accountId': id,
                  },
                );
              }
              NotificationService().showLocalNotification(
                title: 'Instagram Account Deleted',
                body: 'An Instagram account was deleted successfully.',
                payload: {'type': 'instagram_account_deleted', 'accountId': id},
              );
              FcmSenderService().sendNotification(
                title: 'Instagram Account Deleted',
                body: 'An Instagram account was deleted successfully.',
              );
            } catch (e) {
              debugPrint('⚠️ [InstagramProvider] Notification error: $e');
            }
            await loadAllAccounts();
          }
        }
    );
    _setInitialLoading(false);
  }

  Future<void> logout() async {
    _setInitialLoading(true);
    try {
      await instagramRepository.clearInstagramData();
      await instagramRepository.revokeInstagramAccess();
    } catch (e) {
      debugPrint("Logout error: $e");
    }
    _userProfile = null;
    _accessToken = null;
    _isAuthenticated = false;
    _accounts.clear();
    notifyListeners();
    _setInitialLoading(false);
  }

  void _setInitialLoading(bool v) { _isLoading = v; notifyListeners(); }

  void _showToast(String msg, {bool isError = false}) {
    Fluttertoast.showToast(
      msg: msg,
      backgroundColor: isError ? Colors.red : Colors.green,
      textColor: Colors.white,
      gravity: ToastGravity.BOTTOM,
    );
  }

  Future<void> addAndConnectAccount(String id) async {
    await toggleAccountConnection(id, true);
  }
}
