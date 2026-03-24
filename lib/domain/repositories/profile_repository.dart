import 'package:graphql_flutter/graphql_flutter.dart';

class ProfileRepository {
  final GraphQLClient client;

  ProfileRepository(this.client);

  static const String updateUserMutation = """
    mutation UpdateUser(
      \$id: ID!,
      \$username: String,
      \$pseudonym: String,
      \$picture: String,
      \$number: String,
      \$mainSuperAdminId: ID
    ) {
      updateuser(
        id: \$id,
        username: \$username,
        pseudonym: \$pseudonym,
        picture: \$picture,
        number: \$number,
        mainSuperAdminId: \$mainSuperAdminId
      ) {
        success
        error
      }
    }
  """;

  Future<bool> updateUser(Map<String, dynamic> variables) async {
    final result = await client.mutate(
      MutationOptions(
        document: gql(updateUserMutation),
        variables: variables,
      ),
    );

    if (result.hasException) return false;

    final response = result.data?['updateuser'];
    return response?['success'] == true || response?['success'] == 1;
  }
}
