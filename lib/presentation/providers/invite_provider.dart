import 'package:flutter/foundation.dart';

import 'package:flutter/foundation.dart';

import '../../domain/repositories/notification_repository.dart';
import '../../domain/repositories/invite_repository.dart';

class InviteProvider extends ChangeNotifier {
  InviteRepository _inviteRepository;
  NotificationRepository _notificationRepository;

  InviteProvider({
    required InviteRepository inviteRepository,
    required NotificationRepository notificationRepository,
  })  : _inviteRepository = inviteRepository,
        _notificationRepository = notificationRepository;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  void updateRepositories({
    required InviteRepository inviteRepository,
    required NotificationRepository notificationRepository,
  }) {
    _inviteRepository = inviteRepository;
    _notificationRepository = notificationRepository;
  }

  void _setInitialLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  Future<void> inviteUser({
    required String superAdminId,
    String? managerId,
    String? stripeId,
    required List<Map<String, dynamic>> argsArray,
    String? inviterName,
  }) async {
    _setInitialLoading(true);
    _setError(null);

    try {
      await _inviteRepository.inviteUser(
        superAdminId: superAdminId,
        managerId: managerId,
        stripeId: stripeId,
        argsArray: argsArray,
      );

      if (kDebugMode) {
        debugPrint(
          '✅ Invite sent to ${argsArray.map((e) => e['email']).join(', ')} by ${inviterName ?? 'unknown'}',
        );
      }
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setInitialLoading(false);
    }
  }
  Future<void> addMember({
    required String organizationId,
    required String userId,
    required String role,
  }) async {
    _setInitialLoading(true);
    _setError(null);
    try {
      await _inviteRepository.addMember(
        organizationId: organizationId,
        userId: userId,
        role: role,
      );

      await _notificationRepository.sendNotification(
        userId: userId,
        title: 'Added to workspace',
        body: 'You were added as $role',
        data: {
          'type': 'member_added',
          'orgId': organizationId,
          'role': role,
        },
      );
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setInitialLoading(false);
    }
  }
}

