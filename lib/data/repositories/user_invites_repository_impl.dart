import 'package:graphql_flutter/graphql_flutter.dart';
import '../../domain/repositories/invite_repository.dart';

class InviteRepositoryImpl implements InviteRepository {
  final GraphQLClient client;

  InviteRepositoryImpl(this.client);

  /// Invite a new user by email to an organization / workspace
  Future<void> inviteUser({
    required String superAdminId,
    String? managerId,
    String? stripeId,
    required List<Map<String, dynamic>> argsArray,
  }) async {
    const String mutation = r'''
    mutation inviteUser(
      $argsArray: [invite_agents_data!]
      $superAdminId: ID!
      $managerId: ID
      $stripe_id: String
    ) {
      inviteUser(
        argsArray: $argsArray
        superAdminId: $superAdminId
        managerId: $managerId
        stripe_id: $stripe_id
      ) {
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
          'argsArray': argsArray,
          'superAdminId': superAdminId,
          'managerId': managerId,
          'stripe_id': stripeId,
        },
      ),
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    final data = result.data?['inviteUser'];
    if (data == null || data['success'] != true) {
      throw Exception(data?['error'] ?? 'Failed to invite user');
    }
  }

  /// Add an existing user as member of an organization
  Future<void> addMember({
    required String organizationId,
    required String userId,
    required String role,
  }) async {
    const String mutation = r'''
      mutation AddMember($orgId: ID!, $userId: ID!, $role: String!) {
        addOrganizationMember(
          organizationId: $orgId,
          userId: $userId,
          role: $role
        ) {
          success
          error
        }
      }
    ''';

    final result = await client.mutate(
      MutationOptions(
        document: gql(mutation),
        variables: {
          'orgId': organizationId,
          'userId': userId,
          'role': role,
        },
      ),
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    final data = result.data?['addOrganizationMember'];
    if (data == null || data['success'] != true) {
      throw Exception(data?['error'] ?? 'Failed to add member');
    }
  }
}