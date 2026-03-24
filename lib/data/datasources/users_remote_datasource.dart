import 'package:graphql_flutter/graphql_flutter.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/users_repository.dart';
import '../models/app_user_model.dart';

abstract class UsersRemoteDataSource {
  Future<UsersList> getUsers(GetUsersParams params);
}

class UsersRemoteDataSourceImpl implements UsersRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  UsersRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  static const String getUsersQuery = """
    query getUsers(\$cursor: Int, \$limit: Int, \$roleID: Int, \$query: String, \$panelType: String!, \$mainSuperAdminId: ID!, \$needPage: Boolean, \$deletedUsersOnly: Int) {
      getUsers(
        cursor: \$cursor
        limit: \$limit
        roleID: \$roleID
        query: \$query
        panelType: \$panelType
        mainSuperAdminId: \$mainSuperAdminId
        needPage: \$needPage
        deletedUsersOnly: \$deletedUsersOnly
      ) {
        users {
          id
          picture
          pseudonym
          name
          jobTitle
          username
          email
          status
          createdAt
          agentlimitchatassign
          agentcommentlimit
          designation {
            id
            name
            paneltype
            __typename
          }
          number
          pagesIdArray
          commentPages
          mainSuperAdminId
          __typename
        }
        hasNextPage
        __typename
      }
    }
  """;

  @override
  Future<UsersList> getUsers(GetUsersParams params) async {
    try {
      // Build variables map, only including non-null values
      // Convert mainSuperAdminId to int if it's a string
      int? mainSuperAdminIdInt;
      try {
        mainSuperAdminIdInt = int.tryParse(params.mainSuperAdminId);
            } catch (e) {
        // Don't log sensitive errors
      }

      final Map<String, dynamic> variables = {
        'cursor': params.cursor ?? 0,
        'limit': params.limit ?? 10,
        'query': params.query ?? '',
        'panelType': params.panelType,
        'mainSuperAdminId': mainSuperAdminIdInt ?? params.mainSuperAdminId, // Try int first, fallback to string
        'needPage': params.needPage ?? true,
      };

      // Only add optional parameters if they are not null
      if (params.roleID != null) {
        variables['roleID'] = params.roleID;
      }
      // Only add deletedUsersOnly if explicitly provided (null means show active/non-deleted users)
      // Don't include it in variables if it's null
      if (params.deletedUsersOnly != null) {
        variables['deletedUsersOnly'] = params.deletedUsersOnly;
      }

      // Debug: Print variables being sent
      // Remove null values from variables to avoid sending them to GraphQL
      final cleanVariables = Map<String, dynamic>.from(variables);
      cleanVariables.removeWhere((key, value) => value == null);

      final QueryOptions options = QueryOptions(
        document: gql(getUsersQuery),
        variables: cleanVariables,
        fetchPolicy: FetchPolicy.networkOnly, // Force network request, ignore cache
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : result.exception?.linkException?.toString() ?? 'Failed to fetch users';
        throw ServerFailure(errorMessage);
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getUsers'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format: getUsers field not found');
      }

      // Ensure responseData is a Map
      if (responseData is! Map<String, dynamic>) {
        throw const ServerFailure('Invalid response format: getUsers is not a map');
      }

      // Check if users is null - this might indicate a server-side error
      if (responseData['users'] == null && responseData['hasNextPage'] == null) {
        // Check if there's an error message in the response
        final errorMsg = responseData['error'] ?? 
                        responseData['message'] ?? 
                        'Server returned null for users and hasNextPage. This might indicate an authentication or permission issue.';
        
        // Return empty list instead of throwing error, so UI can show "No users"
        return const UsersListModel(
          users: [],
          hasNextPage: false,
        );
      }

      return UsersListModel.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to fetch users: ${e.toString()}');
    }
  }
}
