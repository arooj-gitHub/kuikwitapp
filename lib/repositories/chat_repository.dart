import 'package:graphql_flutter/graphql_flutter.dart';

class ChatRepository {
  final GraphQLClient _client;

  ChatRepository(this._client);

  Future<QueryResult> fetchLastChatBySourceWithPagination({
    required int agentId,
    required String source,
    required int limit,
    required String cursor,
    String query = "",
  }) async {
    const queryString = r'''
      query lastChatBySourceWithPagination(
        $agentId: Int!,
        $source: String!,
        $limit: Int!,
        $cursor: String!,
        $query: String
      ) {
        lastChatBySourceWithPagination(
          agentId: $agentId,
          source: $source,
          limit: $limit,
          cursor: $cursor,
          query: $query
        ) {
          dataCounts
          hasNextPage
          nextCursor
          chatDetails {
            id
            inboxId
            customerName
            customerPicture
            source
            chatorder
            messageId
            messagetext
            messagetimestamp
            read
            marknottoaddinchatcircle
            labels
            agentId
            salesDone
            customerId
            pageId
            pageName
            accesstoken
          }
        }
      }
    ''';

    final options = QueryOptions(
      document: gql(queryString),
      variables: {
        'agentId': agentId,
        'source': source,
        'limit': limit,
        'cursor': cursor,
        'query': query,
      },
    );

    return await _client.query(options);
  }

  Future<QueryResult> fetchUsers({
    required int cursor,
    required int limit,
    required String panelType,
    required int mainSuperAdminId,
    required int roleId,
    String query = "",
  }) async {
    const queryString = r'''
      query getUsers(
        $cursor: Int!,
        $limit: Int!,
        $panelType: String!,
        $mainSuperAdminId: Int!,
        $roleID: Int!,
        $query: String
      ) {
        getUsers(
          cursor: $cursor,
          limit: $limit,
          panelType: $panelType,
          mainSuperAdminId: $mainSuperAdminId,
          roleID: $roleID,
          query: $query
        ) {
          hasNextPage
          users {
            id
            picture
            pagesIdArray
            username
            pseudonym
            jobTitle
            name
            email
            status
            agentlimitchatassign
            isUserLoggedIn
            designation {
              id
              name
              paneltype
            }
            number
            createdAt
          }
        }
      }
    ''';

    final options = QueryOptions(
      document: gql(queryString),
      variables: {
        'cursor': cursor,
        'limit': limit,
        'panelType': panelType,
        'mainSuperAdminId': mainSuperAdminId,
        'roleID': roleId,
        'query': query,
      },
    );

    return await _client.query(options);
  }

  Future<QueryResult> getUserOnline({required bool status}) async {
    const mutationString = r'''
      mutation getUserOnline($status: Boolean!) {
        getUserOnline(status: $status) {
          success
          error
          result
        }
      }
    ''';

    final options = MutationOptions(
      document: gql(mutationString),
      variables: {
        'status': status,
      },
    );

    return await _client.mutate(options);
  }

  Future<QueryResult> chatTransfer({
    required int inboxId,
    required int agentId,
    required String loginAgentName,
    required String transferAgentName,
  }) async {
    const mutationString = r'''
      mutation chatTransfer(
        $inboxId: Int!,
        $agentId: Int!,
        $loginAgentName: String!,
        $transferAgentName: String!
      ) {
        chatTransfer(
          inboxId: $inboxId,
          agentId: $agentId,
          loginAgentName: $loginAgentName,
          transferAgentName: $transferAgentName
        ) {
          success
          error
          result
        }
      }
    ''';

    final options = MutationOptions(
      document: gql(mutationString),
      variables: {
        'inboxId': inboxId,
        'agentId': agentId,
        'loginAgentName': loginAgentName,
        'transferAgentName': transferAgentName,
      },
    );

    return await _client.mutate(options);
  }

  Future<QueryResult> getChatNotes({required int inboxId}) async {
    const queryString = r'''
      query getChatNotes($inboxId: Int!) {
        getChatNotes(inboxId: $inboxId)
      }
    ''';

    final options = QueryOptions(
      document: gql(queryString),
      variables: {
        'inboxId': inboxId,
      },
    );

    return await _client.query(options);
  }

  Future<QueryResult> updateChatNote({
    required int inboxId,
    required String chatNote,
  }) async {
    const mutationString = r'''
      mutation updatechatnote($inboxId: Int!, $chatnote: String!) {
        updatechatnote(inboxId: $inboxId, chatnote: $chatnote) {
          success
          error
          result
        }
      }
    ''';

    final options = MutationOptions(
      document: gql(mutationString),
      variables: {
        'inboxId': inboxId,
        'chatnote': chatNote,
      },
    );

    return await _client.mutate(options);
  }

  Future<QueryResult> getChatLabels({required int inboxId}) async {
    const queryString = r'''
      query getChatLabels($inboxId: Int!) {
        getChatLabels(inboxId: $inboxId)
      }
    ''';

    final options = QueryOptions(
      document: gql(queryString),
      variables: {
        'inboxId': inboxId,
      },
    );

    return await _client.query(options);
  }

  Future<QueryResult> addChatLabel({
    required int inboxId,
    required int agentId,
    required String messagetext,
  }) async {
    const mutationString = r'''
      mutation addChatLabel(
        $inboxId: Int!,
        $agentId: Int!,
        $messagetext: String!
      ) {
        addChatLabel(
          inboxId: $inboxId,
          agentId: $agentId,
          messagetext: $messagetext
        ) {
          success
          error
          result
        }
      }
    ''';

    final options = MutationOptions(
      document: gql(mutationString),
      variables: {
        'inboxId': inboxId,
        'agentId': agentId,
        'messagetext': messagetext,
      },
    );

    return await _client.mutate(options);
  }

  Future<QueryResult> removeChatLabel({
    required int inboxId,
    required int agentId,
    required String messagetext,
  }) async {
    const mutationString = r'''
      mutation removeChatLabel(
        $inboxId: Int!,
        $agentId: Int!,
        $messagetext: String!
      ) {
        removeChatLabel(
          inboxId: $inboxId,
          agentId: $agentId,
          messagetext: $messagetext
        ) {
          success
          error
          result
        }
      }
    ''';

    final options = MutationOptions(
      document: gql(mutationString),
      variables: {
        'inboxId': inboxId,
        'agentId': agentId,
        'messagetext': messagetext,
      },
    );

    return await _client.mutate(options);
  }

  Future<QueryResult> closeChat({
    required int inboxId,
    required int agentId,
  }) async {
    const mutationString = r'''
      mutation closeChat( $inboxId: Int!,
        $agentId: Int!){
        removeChatLabel(
          inboxId: $inboxId,
          agentId: $agentId,
          messagetext: $messagetext
        ) {
          success
          error
          result
        }
        }
        ''';
    final options = MutationOptions(
      document: gql(mutationString),
      variables: {
        'inboxId': inboxId,
        'agentId': agentId,
      },
    );

    return await _client.mutate(options);
  }
}
