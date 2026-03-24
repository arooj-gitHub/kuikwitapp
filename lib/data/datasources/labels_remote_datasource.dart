import 'package:graphql_flutter/graphql_flutter.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/label.dart';
import '../../domain/repositories/labels_repository.dart';
import '../models/label_model.dart';

abstract class LabelsRemoteDataSource {
  Future<List<Label>> getLabels(GetLabelsParams params);
  Future<bool> addLabel(AddLabelParams params);
  Future<bool> updateLabel({required String labelId, required String label});
  Future<bool> removeLabel({required String labelId});
}

class LabelsRemoteDataSourceImpl implements LabelsRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  LabelsRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  static const String getLabelsQuery = """
    query getUserLabels(\$mainSuperAdminId: ID!, \$agentId: ID!, \$type: String!, \$search: String) {
      getUserLabels(
        mainSuperAdminId: \$mainSuperAdminId
        agentId: \$agentId
        type: \$type
        search: \$search
      ) {
        id
        label
        mainSuperAdminId
        agentId
        createdAt
        author
        type
        __typename
      }
    }
  """;

  @override
  Future<List<Label>> getLabels(GetLabelsParams params) async {
    try {
      final Map<String, dynamic> variables = {
        'mainSuperAdminId': params.mainSuperAdminId,
        'agentId': params.agentId,
        'type': params.type,
      };

      // Only add search if it's not null and not empty
      if (params.search != null && params.search!.isNotEmpty) {
        variables['search'] = params.search;
      }

      final QueryOptions options = QueryOptions(
        document: gql(getLabelsQuery),
        variables: variables,
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : result.exception?.linkException?.toString() ?? 'Failed to fetch labels';
        throw ServerFailure(errorMessage);
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getUserLabels'];

      if (responseData == null) {
        return []; // Return empty list if no data
      }

      // Handle response as a list
      List<dynamic> labelsList = [];
      if (responseData is List) {
        labelsList = responseData;
      } else {
        return [];
      }

      return labelsList
          .map((json) => LabelModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to fetch labels: ${e.toString()}');
    }
  }

  static const String addLabelMutation = """
    mutation addUserLabel(\$label: String!, \$mainSuperAdminId: ID!, \$agentId: ID!, \$type: String!, \$author: String!) {
      addUserLabel(
        label: \$label
        mainSuperAdminId: \$mainSuperAdminId
        agentId: \$agentId
        type: \$type
        author: \$author
      ) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<bool> addLabel(AddLabelParams params) async {
    try {
      final Map<String, dynamic> variables = {
        'mainSuperAdminId': params.mainSuperAdminId,
        'agentId': params.agentId,
        'type': params.type,
        'label': params.label,
        'author': params.author,
      };

      final MutationOptions options = MutationOptions(
        document: gql(addLabelMutation),
        variables: variables,
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : result.exception?.linkException?.toString() ?? 'Failed to add label';
        throw ServerFailure(errorMessage);
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['addUserLabel'];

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
        throw ServerFailure(error ?? 'Failed to add label');
      }

      return success;
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to add label: ${e.toString()}');
    }
  }

  static const String updateLabelMutation = """
    mutation updateUserLabel(\$labelId: ID!, \$label: String!) {
      updateUserLabel(labelId: \$labelId, label: \$label) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<bool> updateLabel({required String labelId, required String label}) async {
    try {
      final Map<String, dynamic> variables = {
        'labelId': labelId,
        'label': label,
      };

      final MutationOptions options = MutationOptions(
        document: gql(updateLabelMutation),
        variables: variables,
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : result.exception?.linkException?.toString() ?? 'Failed to update label';
        throw ServerFailure(errorMessage);
      }

      final responseData = result.data?['updateUserLabel'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      bool success = responseData['success'] == 1 || responseData['success'] == true;
      if (!success) {
        throw ServerFailure(responseData['error'] ?? 'Failed to update label');
      }

      return true;
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to update label: ${e.toString()}');
    }
  }

  static const String removeLabelMutation = """
    mutation removeUserLabel(\$labelId: ID!) {
      removeUserLabel(labelId: \$labelId) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<bool> removeLabel({required String labelId}) async {
    try {
      final Map<String, dynamic> variables = {
        'labelId': labelId,
      };

      final MutationOptions options = MutationOptions(
        document: gql(removeLabelMutation),
        variables: variables,
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : result.exception?.linkException?.toString() ?? 'Failed to remove label';
        throw ServerFailure(errorMessage);
      }

      final responseData = result.data?['removeUserLabel'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      bool success = responseData['success'] == 1 || responseData['success'] == true;
      if (!success) {
        throw ServerFailure(responseData['error'] ?? 'Failed to remove label');
      }

      return true;
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to remove label: ${e.toString()}');
    }
  }
}
