import 'package:graphql_flutter/graphql_flutter.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/helper_functions.dart';
import '../models/chat_count_model.dart';
import '../models/dashboard_user_model.dart';
import '../models/chat_count_per_page_per_day_model.dart';
import '../models/pending_chats_model.dart';

abstract class DashboardRemoteDataSource {
  Future<ChatCountModel> getUserActiveChatCount({
    required List<int> agentId,
    String? timeFrame,
  });

  Future<ChatCountModel> getUserSalesDoneCount({
    required List<int> agentId,
    String? timeFrame,
  });

  Future<ChatCountModel> getUserClosedChats({
    required List<int> agentId,
    String? timeFrame,
  });

  Future<ChatCountModel> getUserTotalChatCount({
    required List<int> agentId,
    String? timeFrame,
  });

  Future<DashboardUsersListModel> getDashboardUsers({
    String? paneltype,
    int? mainSuperAdminId,
    int? agentId,
    String? query,
    int? subscriptionAgentId,
    int? cursor,
    int? limit,
  });

  Future<List<ChatCountPerPagePerDayModel>> getChatCountPerPagePerDay({
    required List<int> agentId,
    required String source,
    String? timeFrame,
  });

  Future<PendingChatsModel> getUserPendingChatsData({
    required int agentId,
  });
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  DashboardRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  @override
  Future<ChatCountModel> getUserActiveChatCount({
    required List<int> agentId,
    String? timeFrame,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String getUserActiveChatCountQuery = """
        query getUserActiveChatCount(\$agentId: [ID], \$timeFrame: String) {
          getUserActiveChatCount(agentId: \$agentId, timeFrame: \$timeFrame) {
            success
            error
            count
            __typename
          }
        }
      """;

      final QueryOptions options = QueryOptions(
        document: gql(getUserActiveChatCountQuery),
        variables: {
          'agentId': agentId,
          if (timeFrame != null) 'timeFrame': timeFrame,
        },
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get active chat count',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getUserActiveChatCount'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return ChatCountModel.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get active chat count: ${e.toString()}');
    }
  }

  @override
  Future<ChatCountModel> getUserSalesDoneCount({
    required List<int> agentId,
    String? timeFrame,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String getUserSalesDoneCountQuery = """
        query getUserSalesDoneCount(\$agentId: [ID], \$timeFrame: String) {
          getUserSalesDoneCount(agentId: \$agentId, timeFrame: \$timeFrame) {
            success
            error
            count
            __typename
          }
        }
      """;

      final QueryOptions options = QueryOptions(
        document: gql(getUserSalesDoneCountQuery),
        variables: {
          'agentId': agentId,
          if (timeFrame != null) 'timeFrame': timeFrame,
        },
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get sales done count',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getUserSalesDoneCount'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return ChatCountModel.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get sales done count: ${e.toString()}');
    }
  }

  @override
  Future<ChatCountModel> getUserClosedChats({
    required List<int> agentId,
    String? timeFrame,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String getUserClosedChatsQuery = """
        query getUserClosedChats(\$agentId: [ID], \$timeFrame: String) {
          getUserClosedChats(agentId: \$agentId, timeFrame: \$timeFrame) {
            success
            error
            count
            __typename
          }
        }
      """;

      final QueryOptions options = QueryOptions(
        document: gql(getUserClosedChatsQuery),
        variables: {
          'agentId': agentId,
          if (timeFrame != null) 'timeFrame': timeFrame,
        },
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get closed chats',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getUserClosedChats'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return ChatCountModel.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get closed chats: ${e.toString()}');
    }
  }

  @override
  Future<ChatCountModel> getUserTotalChatCount({
    required List<int> agentId,
    String? timeFrame,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String getUserTotalChatCountQuery = """
        query getUserTotalChatCount(\$agentId: [ID], \$timeFrame: String) {
          getUserTotalChatCount(agentId: \$agentId, timeFrame: \$timeFrame) {
            success
            error
            count
            __typename
          }
        }
      """;

      final QueryOptions options = QueryOptions(
        document: gql(getUserTotalChatCountQuery),
        variables: {
          'agentId': agentId,
          if (timeFrame != null) 'timeFrame': timeFrame,
        },
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get total chat count',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getUserTotalChatCount'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return ChatCountModel.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get total chat count: ${e.toString()}');
    }
  }

  @override
  Future<DashboardUsersListModel> getDashboardUsers({
    String? paneltype,
    int? mainSuperAdminId,
    int? agentId,
    String? query,
    int? subscriptionAgentId,
    int? cursor,
    int? limit,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String getDashboardUsersQuery = """
        query getDashboardUsers(\$paneltype: String, \$mainSuperAdminId: ID, \$agentId: ID, \$query: String, \$subscriptionAgentId: ID, \$cursor: Int, \$limit: Int) {
          getDashboardUsers(
            paneltype: \$paneltype
            mainSuperAdminId: \$mainSuperAdminId
            agentId: \$agentId
            query: \$query
            subscriptionAgentId: \$subscriptionAgentId
            cursor: \$cursor
            limit: \$limit
          ) {
            success
            error
            count
            hasNextPage
            data {
              loggedIn
              isOnline
              isConnected
              agentId
              username
              picture
              mainSuperAdminId
              managerId
              __typename
            }
            __typename
          }
        }
      """;

      final Map<String, dynamic> variables = {};
      if (paneltype != null) variables['paneltype'] = paneltype;
      if (mainSuperAdminId != null) variables['mainSuperAdminId'] = mainSuperAdminId;
      if (agentId != null) variables['agentId'] = agentId.toString();
      if (query != null) variables['query'] = query;
      if (subscriptionAgentId != null) variables['subscriptionAgentId'] = subscriptionAgentId;
      if (cursor != null) variables['cursor'] = cursor;
      if (limit != null) variables['limit'] = limit;

      final QueryOptions options = QueryOptions(
        document: gql(getDashboardUsersQuery),
        variables: variables,
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get dashboard users',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getDashboardUsers'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return DashboardUsersListModel.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get dashboard users: ${e.toString()}');
    }
  }

  @override
  Future<List<ChatCountPerPagePerDayModel>> getChatCountPerPagePerDay({
    required List<int> agentId,
    required String source,
    String? timeFrame,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String getChatCountPerPagePerDayQuery = """
        query getChatCountPerPagePerDay(\$agentId: [ID], \$source: String!, \$timeFrame: String) {
          getChatCountPerPagePerDay(
            agentId: \$agentId
            source: \$source
            timeFrame: \$timeFrame
          ) {
            success
            error
            result
            __typename
          }
        }
      """;

      final Map<String, dynamic> variables = {
        'agentId': agentId,
        'source': source,
      };
      if (timeFrame != null) variables['timeFrame'] = timeFrame;

      final QueryOptions options = QueryOptions(
        document: gql(getChatCountPerPagePerDayQuery),
        variables: variables,
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get chat count per page per day',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['getChatCountPerPagePerDay'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] != 1 && responseData['success'] != true) {
        throw ServerFailure(responseData['error']?.toString() ?? 'Failed to get chat count per page per day');
      }

      final resultString = responseData['result']?.toString();
      if (resultString == null || resultString.isEmpty) {
        return [];
      }

      return ChatCountPerPagePerDayModel.fromJsonString(resultString);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get chat count per page per day: ${e.toString()}');
    }
  }

  @override
  Future<PendingChatsModel> getUserPendingChatsData({
    required int agentId,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      const String userPendingChatsDataQuery = """
        query userPendingChatsData(\$agentId: ID!) {
          userPendingChatsData(agentId: \$agentId) {
            success
            error
            result
            __typename
          }
        }
      """;

      final QueryOptions options = QueryOptions(
        document: gql(userPendingChatsDataQuery),
        variables: {
          'agentId': agentId,
        },
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get pending chats data',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['userPendingChatsData'];
      
      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] != 1 && responseData['success'] != true) {
        throw ServerFailure(responseData['error']?.toString() ?? 'Failed to get pending chats data');
      }

      final resultString = responseData['result']?.toString();
      if (resultString == null || resultString.isEmpty) {
        return const PendingChatsModel(
          facebook: 0,
          whatsapp: 0,
          instagram: 0,
          success: true,
        );
      }

      return PendingChatsModel.fromJsonString(resultString);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get pending chats data: ${e.toString()}');
    }
  }
}
