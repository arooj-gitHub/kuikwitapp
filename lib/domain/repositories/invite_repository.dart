abstract class InviteRepository {
  Future<void> inviteUser({
    required String superAdminId,
    String? managerId,
    String? stripeId,
    required List<Map<String, dynamic>> argsArray,
  });

  Future<void> addMember({
    required String organizationId,
    required String userId,
    required String role,
  });
}
