import 'package:graphql_flutter/graphql_flutter.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/canned_response.dart';
import '../../domain/repositories/canned_responses_repository.dart';
import '../models/canned_response_model.dart';

abstract class CannedResponsesRemoteDataSource {
  Future<List<CannedResponse>> getCannedResponses(GetCannedResponsesParams params);
  Future<bool> addCannedResponse(AddCannedResponseParams params);
  Future<bool> updateCannedResponse(UpdateCannedResponseParams params);
  Future<bool> deleteCannedResponse(DeleteCannedResponseParams params);
}

class CannedResponsesRemoteDataSourceImpl implements CannedResponsesRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  CannedResponsesRemoteDataSourceImpl({required this.clientFactory});


  GraphQLClient get client => clientFactory();

  static const String getCannedResponsesQuery = """
    query getUserCannedResponses(\$mainSuperAdminId: ID!, \$agentId: ID!, \$type: String!, \$search: String) {
      getUserCannedResponses(
        mainSuperAdminId: \$mainSuperAdminId
        agentId: \$agentId
        type: \$type
        search: \$search
      ) {
        id
        short
        long
        mainSuperAdminId
        agentId
        createdAt
        type
        __typename
      }
    }
  """;

  @override
  Future<List<CannedResponse>> getCannedResponses(GetCannedResponsesParams params) async {
    try {
      // Convert mainSuperAdminId to int if it's a string
      int? mainSuperAdminIdInt;
      try {
        mainSuperAdminIdInt = int.tryParse(params.mainSuperAdminId);
            } catch (e) {
        // Don't log sensitive errors
      }

      final Map<String, dynamic> variables = {
        'mainSuperAdminId': mainSuperAdminIdInt ?? params.mainSuperAdminId,
        'agentId': params.agentId,
        'type': params.type,
      };

      // Only add search if it's not null and not empty
      if (params.search != null && params.search!.isNotEmpty) {
        variables['search'] = params.search;
      }

      final QueryOptions options = QueryOptions(
        document: gql(getCannedResponsesQuery),
        variables: variables,
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : result.exception?.linkException?.toString() ?? 'Failed to fetch canned responses';
        throw ServerFailure(errorMessage);
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getUserCannedResponses'];

      if (responseData == null) {
        return []; // Return empty list if no data
      }

      // Handle response as a list
      List<dynamic> responsesList = [];
      if (responseData is List) {
        responsesList = responseData;
      } else {
        return [];
      }

      return responsesList
          .map((json) => CannedResponseModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to fetch canned responses: ${e.toString()}');
    }
  }

  static const String addCannedResponseMutation = """
    mutation addUserCannedResponse(\$mainSuperAdminId: ID!, \$agentId: ID!, \$type: String!, \$short: String!, \$long: String!) {
      addUserCannedResponse(
        mainSuperAdminId: \$mainSuperAdminId
        agentId: \$agentId
        type: \$type
        short: \$short
        long: \$long
      ) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<bool> addCannedResponse(AddCannedResponseParams params) async {
    try {
      // Convert mainSuperAdminId to int if it's a string
      int? mainSuperAdminIdInt;
      try {
        if (params.mainSuperAdminId is String) {
          mainSuperAdminIdInt = (params.mainSuperAdminId);
        } else {
          mainSuperAdminIdInt = params.mainSuperAdminId;
        }
      
      } catch (e) {
        // Don't log sensitive errors
      }

      final Map<String, dynamic> variables = {
        'mainSuperAdminId': mainSuperAdminIdInt ?? params.mainSuperAdminId,
        'agentId': params.agentId,
        'type': params.type,
        'short': params.short,
        'long': params.long,
      };

      final MutationOptions options = MutationOptions(
        document: gql(addCannedResponseMutation),
        variables: variables,
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : result.exception?.linkException?.toString() ?? 'Failed to add canned response';
        throw ServerFailure(errorMessage);
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['addUserCannedResponse'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      // Handle success field - can be bool, int (0/1), or string
      bool success = false;
      if (responseData['success'] != null) {
        if (responseData['success'] is bool) {
          success = responseData['success'] as bool;
        } else if (responseData['success'] is int) {
          success = (responseData['success'] as int) == 1;
        } else if (responseData['success'] is String) {
          success = responseData['success'].toString().toLowerCase() == 'true' || 
                    responseData['success'].toString() == '1';
        }
      }
      
      final error = responseData['error'] as String?;

      if (!success) {
        throw ServerFailure(error ?? 'Failed to add canned response');
      }

      return success;
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to add canned response: ${e.toString()}');
    }
  }

  static const String updateCannedResponseMutation = """
    mutation updateUserCannedResponse(\$responseId: ID!, \$short: String!, \$long: String!) {
      updateUserCannedResponse(
        responseId: \$responseId
        short: \$short
        long: \$long

      ) {
        success
        error
        __typename
      }
    }
  """;

  @override
  Future<bool> updateCannedResponse(UpdateCannedResponseParams params) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(updateCannedResponseMutation),
        variables: {
          'responseId': params.responseId,
          'short': params.short,
          'long': params.long,

        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(result.exception?.graphqlErrors.firstOrNull?.message ?? 'Failed to update canned response');
      }

      final data = result.data?['updateUserCannedResponse'];
      if (data == null) throw const ServerFailure('No data received');

      if (data['success'] == true || data['success'] == 1 || data['success'] == 'true') {
        return true;
      }
      throw ServerFailure(data['error'] ?? 'Failed to update canned response');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to update canned response: ${e.toString()}');
    }
  }

  static const String deleteCannedResponseMutation = """
    mutation removeUserCannedResponse(\$responseId: ID!) {
      removeUserCannedResponse(responseId: \$responseId) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<bool> deleteCannedResponse(DeleteCannedResponseParams params) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(deleteCannedResponseMutation),
        variables: {'responseId': params.id},
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(result.exception?.graphqlErrors.firstOrNull?.message ?? 'Failed to delete canned response');
      }

      final data = result.data?['removeUserCannedResponse'];
      if (data == null) throw const ServerFailure('No data received');

      if (data['success'] == true || data['success'] == 1 || data['success'] == 'true') {
        return true;
      }
      throw ServerFailure(data['error'] ?? 'Failed to delete canned response');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to delete canned response: ${e.toString()}');
    }
  }
}
