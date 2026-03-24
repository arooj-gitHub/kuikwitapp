import 'package:graphql_flutter/graphql_flutter.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/helper_functions.dart';

abstract class UserStatusRemoteDataSource {
  Future<Map<String, dynamic>> getUserOnline({required bool status});
}

class UserStatusRemoteDataSourceImpl implements UserStatusRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  UserStatusRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  static const String getUserOnlineMutation = """
    mutation getUserOnline(\$status: Boolean!) {
      getUserOnline(status: \$status) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<Map<String, dynamic>> getUserOnline({required bool status}) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      final MutationOptions options = MutationOptions(
        document: gql(getUserOnlineMutation),
        variables: {
          'status': status,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to update user status',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getUserOnline'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return responseData;
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to update user status: ${e.toString()}');
    }
  }
}
