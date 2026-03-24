import 'package:flutter/material.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/helper_functions.dart';
import '../../domain/entities/facebook_page.dart';
import '../../domain/repositories/facebook_repository.dart';
import '../../domain/repositories/notification_repository.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/fcm_sender_service.dart';

// ─── Constants that mirror express.json (development env) ────────────────────
//
//  facebook_app_id  : "182095643716855"
//  FACEBOOK_CONFIG_ID: "3820581194854764"
//
// For production:
//  facebook_app_id  : "350573889779581"
//  FACEBOOK_CONFIG_ID: "335095656328454"
// ─────────────────────────────────────────────────────────────────────────────

class FacebookProvider extends ChangeNotifier {
  final FacebookRepository facebookRepository;
  final NotificationRepository notificationRepository;

  FacebookProvider({
    required this.facebookRepository,
    required this.notificationRepository,
  });

  // ── State ──────────────────────────────────────────────────────────────────
  List<FacebookPage> _pages = []; // backend pages (shown in management screen)
  bool _isInitialLoading = false;
  bool _isSyncing = false;
  String? _error;
  Map<String, dynamic>? _userProfile;
  String? _accessToken;
  String? _mainSuperAdminId;
  List<FacebookPage> _pendingPages = []; // Pages from Graph API not yet synced to backend

  // ── Getters ────────────────────────────────────────────────────────────────
  List<FacebookPage> get pages => _pages;
  bool get isInitialLoading => _isInitialLoading;
  bool get isSyncing => _isSyncing;
  String? get error => _error;
  Map<String, dynamic>? get userProfile => _userProfile;
  String? get accessToken => _accessToken;
  List<FacebookPage> get pendingPages => _pendingPages;

  // ─────────────────────────────────────────────────────────────────────────
  // Native Authentication Flow (Native SDK)
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> authenticateWithFacebook() async {
    debugPrint('🔵 [FB] initiating native authentication…');
    _setSyncing(true);
    _clearError();

    try {
      final result = await facebookRepository.authenticateWithFacebook();

      await result.fold(
            (failure) => throw Exception(_failure2msg(failure)),
            (token) async {
          debugPrint('✅ [FB] native auth success – processing token');
          await _processFacebookToken(token);
        },
      );
    } catch (e) {
      debugPrint('❌ [FB] authenticateWithFacebook error: $e');
      _setError('Facebook connect failed: $e');
    } finally {
      _setSyncing(false);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Token Processing Logic (Used by both Native and WebView flows)
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _processFacebookToken(String shortLivedToken) async {
    try {
      // ── Step 1: Fetch user profile ────────────────────────────────────────
      final profileResult = await facebookRepository.getUserProfile(shortLivedToken);

      late final String fbId;
      late final String email;

      profileResult.fold(
            (failure) => throw Exception(_failure2msg(failure)),
            (profile) {
          _userProfile = profile;
          fbId = profile['id']?.toString() ?? '';
          email = profile['email']?.toString() ?? '';
          debugPrint('✅ [FB] profile fetched – id: $fbId');
        },
      );

      if (fbId.isEmpty) throw Exception('Could not retrieve Facebook user ID');

      // ── Step 2: Exchange short-lived → long-lived token ───────────────────
      String activeToken = shortLivedToken;

      final exchangeResult = await facebookRepository.exchangeFacebookToken(shortLivedToken, fbId);

      exchangeResult.fold(
            (failure) => debugPrint('⚠️ [FB] token exchange failed, using short-lived: ${_failure2msg(failure)}'),
            (data) {
          final longLived = data['longLivedToken'] as String?;
          if (longLived != null && longLived.isNotEmpty) {
            activeToken = longLived;
            debugPrint('✅ [FB] long-lived token obtained');
          }
        },
      );

      _accessToken = activeToken;
      await facebookRepository.saveFacebookAccessToken(activeToken);

      // ── Step 3: Load main-super-admin ID ─────────────────────────────────
      await _ensureMainSuperAdminId();
      final int? adminIdInt = int.tryParse(_mainSuperAdminId ?? '');
      if (adminIdInt == null) throw Exception('Invalid mainSuperAdminId');

      // ── Step 4: Get pages from Graph API ─────────────────────────────────
      final pagesResult = await facebookRepository.getFacebookPages(activeToken);

      await pagesResult.fold(
            (failure) async => throw Exception(_failure2msg(failure)),
            (graphPages) async {
          if (graphPages.isEmpty) {
            showToast('No Facebook pages found on your account', isError: true);
            return;
          }

          debugPrint('✅ [FB] ${graphPages.length} page(s) from Graph API');

          // Store as pending for reference (optional)
          _pendingPages = graphPages;
          _accessToken = activeToken;

          if (hasListeners) notifyListeners();

          // ── Auto-Sync Step ────────────────────────────────────────────────
          // Instead of waiting for user selection, we sync all pages retrieved
          // if they were selected in the Facebook native dialog.
          if (graphPages.isNotEmpty) {
            debugPrint('🚀 [FB] Auto-syncing ${graphPages.length} pages to backend');
            final List<String> pageIds = graphPages.map((p) => p.id).toList();
            await syncSelectedPages(pageIds);
          }
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // OAuth URL – opened in the WebView (Kept for fallback if needed)
  // ─────────────────────────────────────────────────────────────────────────
  Future<String?> getFacebookAuthUrl() async {
    try {
      final result = await facebookRepository.getFacebookOAuthUrl();
      return result.fold((failure) {
        _setError(_failure2msg(failure));
        return null;
      }, (url) => url);
    } catch (e) {
      debugPrint('❌ [FB] getFacebookAuthUrl error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Called by FacebookManagementScreen after the WebView pops the token.
  //
  // Mirrors the React handleFbResponse() callback:
  //   1. GET /me  → id, name, email, picture
  //   2. exchangeFacebookToken mutation → long-lived token
  //   3. GET /{id}/accounts  → page list with per-page access tokens
  //   4. subscribeFacebookPages mutation
  //   5. addPages mutation
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> handleFacebookWebViewSuccess(String shortLivedToken) async {
    debugPrint('🔵 [FB] processing token from WebView…');
    _setSyncing(true);
    _clearError();

    try {
      await _processFacebookToken(shortLivedToken);
    } catch (e) {
      debugPrint('❌ [FB] handleFacebookWebViewSuccess error: $e');
      _setError('Facebook connect failed: $e');
    } finally {
      _setSyncing(false);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Sync selected pages to the backend.
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> syncSelectedPages(List<String> selectedPageIds) async {
    if (selectedPageIds.isEmpty) return;

    _setSyncing(true);
    try {
      await _ensureMainSuperAdminId();
      final int? adminIdInt = int.tryParse(_mainSuperAdminId ?? '');
      final fbId = _userProfile?['id']?.toString() ?? '';
      final email = _userProfile?['email']?.toString() ?? '';
      final activeToken = _accessToken ?? '';

      if (adminIdInt == null || fbId.isEmpty || activeToken.isEmpty) {
        throw Exception('Missing session data (AdminId, FBId, or Token)');
      }

      final List<FacebookPage> selectedPages = _pendingPages
          .where((p) => selectedPageIds.contains(p.id))
          .toList();

      if (selectedPages.isEmpty) {
        _setSyncing(false);
        return;
      }

      // 1. Subscribe pages to webhooks
      final pageIds = selectedPages.map((p) => p.id).toList();
      final pageTokens = selectedPages.map((p) => p.accessToken ?? activeToken).toList();

      await facebookRepository.subscribeFacebookPages(pageIds, pageTokens);

      // 2. Build page objects identical to React
      final List<Map<String, dynamic>> pagesInput = selectedPages.map((p) {
        return {
          'name': p.name,
          'pageId': p.id,
          'accesstoken': p.accessToken ?? activeToken,
          'picture': p.picture ?? '',
          'mainSuperAdminId': adminIdInt,
          'source': 'facebook',
          'email': email,
          'metaId': fbId,
        };
      }).toList();

      // 3. addPages backend mutation
      final addResult = await facebookRepository.addPages(pagesInput);

      await addResult.fold(
            (failure) async => throw Exception(_failure2msg(failure)),
            (success) async {
          if (success) {
            debugPrint('✅ [FB] selected pages added to backend');
            showToast('Facebook pages synced successfully!', isError: false);
            _pendingPages = []; // Clear pending list
            await loadAllPages(force: true);
          }
        },
      );
    } catch (e) {
      debugPrint('❌ [FB] syncSelectedPages error: $e');
      _setError('Sync failed: $e');
    } finally {
      _setSyncing(false);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Load all pages that are stored in the backend (for the management screen).
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> loadAllPages({bool force = false}) async {
    if (_isInitialLoading && !force) return;

    debugPrint('🔵 [FB] loadAllPages (force: $force)');
    _setInitialLoading(true);
    _clearError();

    try {
      await _ensureMainSuperAdminId();
      if (_mainSuperAdminId == null) {
        _setError('User not logged in');
        return;
      }

      // Load stored token if we don't have one yet.
      if (_accessToken == null || _accessToken!.isEmpty) {
        final storedResult = await facebookRepository.getFacebookAccessToken();
        storedResult.fold(
              (_) {},
              (token) {
            if (token != null && token.isNotEmpty) _accessToken = token;
          },
        );
      }

      final result = await facebookRepository.getAllPages(
          _mainSuperAdminId!, 'facebook');

      result.fold(
            (failure) {
          _setError(_failure2msg(failure));
        },
            (pages) {
          _pages = pages;
          debugPrint('✅ [FB] ${pages.length} backend page(s) loaded');
        },
      );
    } catch (e) {
      debugPrint('❌ [FB] loadAllPages error: $e');
      _setError('Failed to load pages');
    } finally {
      _setInitialLoading(false);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Toggle connect / disconnect for a page already in the backend.
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> togglePageConnection(
      String pageId, bool connect, String pageName) async {
    _setInitialLoading(true);
    _clearError();

    final result = connect
        ? await facebookRepository.connectPage(pageId)
        : await facebookRepository.disconnectPage(pageId);

    await result.fold(
          (failure) async {
        _setError(_failure2msg(failure));
        _setInitialLoading(false);
      },
          (success) async {
        if (success) {
          final action = connect ? 'Connected' : 'Disconnected';
          showToast('Page $action successfully', isError: false);

          try {
            FcmSenderService().sendNotification(
              title: '$pageName $action',
              body: '$pageName was $action successfully.',
            );
          } catch (_) {}

          await loadAllPages(force: true);
        } else {
          _setError('Failed to ${connect ? 'connect' : 'disconnect'} page');
          _setInitialLoading(false);
        }
      },
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Delete a page from the backend.
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> deletePage(String pageId, String pageName) async {
    _setInitialLoading(true);
    _clearError();

    final result = await facebookRepository.deletePage(pageId);

    await result.fold(
          (failure) async {
        _setError(_failure2msg(failure));
        _setInitialLoading(false);
      },
          (success) async {
        if (success) {
          showToast('Page deleted successfully', isError: false);
          try {
            FcmSenderService().sendNotification(
              title: '$pageName Deleted',
              body: '$pageName was deleted successfully.',
            );
          } catch (_) {}
          await loadAllPages(force: true);
        } else {
          _setError('Failed to delete page');
          _setInitialLoading(false);
        }
      },
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Helpers – private
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _ensureMainSuperAdminId() async {
    if (_mainSuperAdminId != null && _mainSuperAdminId!.isNotEmpty) return;
    final ud = await HelperFunctions.getUserData();
    _mainSuperAdminId =
        ud?['mainSuperAdminId']?.toString() ?? ud?['id']?.toString();
  }

  void _setInitialLoading(bool v) {
    _isInitialLoading = v;
    if (hasListeners) notifyListeners();
  }

  void _setSyncing(bool v) {
    _isSyncing = v;
    if (hasListeners) notifyListeners();
  }

  void _setError(String msg) {
    _error = msg;
    showToast(msg, isError: true);
    if (hasListeners) notifyListeners();
  }

  void _clearError() {
    _error = null;
    if (hasListeners) notifyListeners();
  }

  String _failure2msg(Failure failure) {
    if (failure is NetworkFailure) return 'No internet connection';
    if (failure is ServerFailure) return failure.message;
    if (failure is FacebookAuthFailure) return failure.message;
    if (failure is AuthFailure) return 'Authentication failed';
    return 'An unexpected error occurred';
  }

  void showToast(String message, {required bool isError}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor:
      isError ? const Color(AppConstants.errorColor) : const Color(AppConstants.primaryColor),
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}
