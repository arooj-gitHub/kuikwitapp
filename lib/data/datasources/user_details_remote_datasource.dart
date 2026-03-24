import 'package:graphql_flutter/graphql_flutter.dart';
import '../../core/errors/failures.dart';

abstract class UserDetailsRemoteDataSource {
  Future<List<Map<String, dynamic>>> getSpecificPages(List<String> idArray);
  Future<List<Map<String, dynamic>>> getAllPages({
    required int mainSuperAdminId,
    required String source,
    bool? onlySelected,
  });
  Future<Map<String, dynamic>> updateUser({
    required String id,
    String? username,
    String? pseudonym,
    String? picture,
    String? number,
    int? status,
    int? agentlimitchatassign,
    int? agentcommentlimit,
    List<String>? pages,
    List<String>? commentPages,
    String? plans,
    int? mainSuperAdminId,
  });
}

class UserDetailsRemoteDataSourceImpl implements UserDetailsRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  UserDetailsRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  static const String getSpecificPagesQuery = r'''
    query getSpecificPages($idArray: [ID!]) {
      getSpecificPages(idArray: $idArray) {
        success
        error
        result {
          id
          name
          pageId
          source
          __typename
        }
        __typename
      }
    }
  ''';

  static const String getAllPagesQuery = r'''
    query getAllPages($mainSuperAdminId: ID!, $source: String!, $onlySelected: Boolean) {
      getAllPages(mainSuperAdminId: $mainSuperAdminId, source: $source, onlySelected: $onlySelected) {
        success
        error
        result {
          id
          name
          pageId
          accesstoken
          source
          __typename
        }
        __typename
      }
    }
  ''';

  static const String updateUserMutation = r'''
    mutation UpdateUser(
      $id: ID!,
      $username: String,
      $pseudonym: String,
      $picture: String,
      $number: String,
      $status: ID,
      $agentlimitchatassign: Int,
      $agentcommentlimit: Int,
      $pages: [String],
      $commentPages: [String],
      $plans: String,
      $mainSuperAdminId: ID
    ) {
      updateuser(
        id: $id
        username: $username
        pseudonym: $pseudonym
        picture: $picture
        number: $number
        status: $status
        agentlimitchatassign: $agentlimitchatassign
        agentcommentlimit: $agentcommentlimit
        pages: $pages
        commentPages: $commentPages
        plans: $plans
        mainSuperAdminId: $mainSuperAdminId
      ) {
        success
        result
        error
        __typename
      }
    }
  ''';

  @override
  Future<List<Map<String, dynamic>>> getSpecificPages(List<String> idArray) async {
    try {
      final result = await client.query(
        QueryOptions(
          document: gql(getSpecificPagesQuery),
          variables: {'idArray': idArray},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.isNotEmpty == true
              ? result.exception!.graphqlErrors.first.message
              : result.exception?.linkException?.toString() ?? 'Failed to fetch specific pages',
        );
      }

      final data = result.data?['getSpecificPages'];
      final success = data?['success'] == true || data?['success'] == 1;
      
      if (!success) {
        throw ServerFailure(data?['error']?.toString() ?? 'Failed to load assigned pages');
      }

      final pages = (data?['result'] as List? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      return pages;
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to fetch specific pages: ${e.toString()}');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getAllPages({
    required int mainSuperAdminId,
    required String source,
    bool? onlySelected,
  }) async {
    try {
      final result = await client.query(
        QueryOptions(
          document: gql(getAllPagesQuery),
          variables: {
            'mainSuperAdminId': mainSuperAdminId,
            'source': source,
            'onlySelected': onlySelected ?? true,
          },
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.isNotEmpty == true
              ? result.exception!.graphqlErrors.first.message
              : result.exception?.linkException?.toString() ?? 'Failed to fetch all pages',
        );
      }

      final data = result.data?['getAllPages'];
      final success = data?['success'] == true || data?['success'] == 1;
      
      if (!success) {
        throw ServerFailure(data?['error']?.toString() ?? 'Failed to load channels');
      }

      final pages = (data?['result'] as List? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      return pages;
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to fetch all pages: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> updateUser({
    required String id,
    String? username,
    String? pseudonym,
    String? picture,
    String? number,
    int? status,
    int? agentlimitchatassign,
    int? agentcommentlimit,
    List<String>? pages,
    List<String>? commentPages,
    String? plans,
    int? mainSuperAdminId,
  }) async {
    try {
      final variables = <String, dynamic>{
        'id': id,
      };

      // Add optional parameters only if they are not null
      if (username != null) variables['username'] = username;
      if (pseudonym != null) variables['pseudonym'] = pseudonym;
      if (picture != null) variables['picture'] = picture;
      if (number != null) variables['number'] = number;
      if (status != null) variables['status'] = status;
      if (agentlimitchatassign != null) variables['agentlimitchatassign'] = agentlimitchatassign;
      if (agentcommentlimit != null) variables['agentcommentlimit'] = agentcommentlimit;
      if (pages != null) variables['pages'] = pages;
      if (commentPages != null) variables['commentPages'] = commentPages;
      if (plans != null) variables['plans'] = plans;
      if (mainSuperAdminId != null) variables['mainSuperAdminId'] = mainSuperAdminId;

      final result = await client.mutate(
        MutationOptions(
          document: gql(updateUserMutation),
          variables: variables,
        ),
      );

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.isNotEmpty == true
              ? result.exception!.graphqlErrors.first.message
              : result.exception?.linkException?.toString() ?? 'Failed to update user',
        );
      }

      final data = result.data?['updateuser'];
      final success = data?['success'] == 1 || data?['success'] == true;
      
      if (!success) {
        throw ServerFailure(data?['error']?.toString() ?? 'Failed to update user');
      }

      return Map<String, dynamic>.from(data as Map);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to update user: ${e.toString()}');
    }
  }
}
