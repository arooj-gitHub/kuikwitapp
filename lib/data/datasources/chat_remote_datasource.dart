import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/errors/failures.dart';
import '../../core/utils/helper_functions.dart';
import '../models/chat_detail_model.dart';

abstract class ChatRemoteDataSource {
  Future<ChatListResponse> getLastChatBySourceWithPagination({
    required String source,
    required String agentId,
    int? limit,
    String? cursor,
    String? query,
    String? filter,
    String? searchInboxId,
  });

  Future<CompleteChatResponse> getCompleteChatByInboxId({
    required String inboxId,
    required bool markChatRead,
    required String source,
  });

  Future<AddChatResponse> addChatToSocialMedia({
    required String customerId,
    required String pageId,
    String? message,
    required String outgoingMessageId,
    required String accesstoken,
    required String agentId,
    required String mainSuperAdminId,
    String? failedMessageId,
    required String source,
    String? inboxId,
    dynamic file,
    String? mediaUrl,
    String? replyId,
  });

  Future<bool> salesDone({
    required String agentId,
    required String inboxId,
  });

  Future<bool> closeChat({
    required String agentId,
    required String inboxId,
  });

  Future<bool> transferChat({
    required String inboxId,
    required String agentId,
    required String transferAgentId,
    required String loginAgentName,
    required String transferAgentName,
  });

  Future<String?> getChatNotes({
    required String inboxId,
  });

  Future<bool> updateChatNote({
    required String inboxId,
    required String chatNote,
  });

  Future<String?> getChatLabels({
    required String inboxId,
  });

  Future<bool> addOrUpdateNotification({
    required String inboxId,
    String? dateandtime,
    String? customerName,
    String? customerPicture,
    bool? update,
  });

  Future<List<SmsDetail>> getAllSmsMessages({
    required String customerId,
    required String agentId,
  });

  Future<AddChatResponse> addchattoTwilio({
    required String agentId,
    required String messagetext,
    required String number,
    required String customerId,
    required String accountSID,
    required String authToken,
    required String twilioNumber,
  });
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final GraphQLClient Function() clientFactory;

  ChatRemoteDataSourceImpl({required this.clientFactory});

  GraphQLClient get client => clientFactory();

  static const String lastChatBySourceWithPaginationQuery = """
    query lastChatBySourceWithPagination(\$source: String!, \$agentId: ID!, \$limit: Int, \$cursor: String, \$query: String, \$filter: String, \$searchInboxId: ID) {
      lastChatBySourceWithPagination(
        source: \$source
        agentId: \$agentId
        limit: \$limit
        cursor: \$cursor
        query: \$query
        filter: \$filter
        searchInboxId: \$searchInboxId
      ) {
        chatDetails {
          id
          messageId
          source
          messagetext
          messagetimestamp
          customerName
          customerPicture
          read
          labels
          marknottoaddinchatcircle
          chatorder
          salesDone
          customerId
          pageId
          pageName
          accesstoken
          agentId
          __typename
        }
        nextCursor
        hasNextPage
        dataCounts
        __typename
      }
    }
  """;

  @override
  Future<ChatListResponse> getLastChatBySourceWithPagination({
    required String source,
    required String agentId,
    int? limit,
    String? cursor,
    String? query,
    String? filter,
    String? searchInboxId,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      int? agentIdInt;
      agentIdInt = int.tryParse(agentId);
    
      final QueryOptions options = QueryOptions(
        document: gql(lastChatBySourceWithPaginationQuery),
        variables: {
          'source': source,
          'agentId': agentIdInt ?? agentId,
          if (limit != null) 'limit': limit,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
          if (query != null && query.isNotEmpty) 'query': query,
          if (filter != null && filter.isNotEmpty) 'filter': filter,
          if (searchInboxId != null) 'searchInboxId': searchInboxId,
        },
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to fetch chats',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['lastChatBySourceWithPagination'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return ChatListResponse.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to fetch chats: ${e.toString()}');
    }
  }

  static const String completeChatByInboxIdQuery = """
    query completeChatByInboxId(\$inboxId: ID!, \$markChatRead: Boolean!, \$source: String!) {
      completeChatByInboxId(
        inboxId: \$inboxId
        markChatRead: \$markChatRead
        source: \$source
      ) {
        source
        chats {
          id
          number
          whatsappNumberId
          replyId
          messageId
          messagetext
          messagetimestamp
          messagetype
          agentId
          deliverytimestamp
          receiptreadtimestamp
          file
          mediatype
          inbox_id
          success
          __typename
        }
        __typename
      }
    }
  """;

  @override
  Future<CompleteChatResponse> getCompleteChatByInboxId({
    required String inboxId,
    required bool markChatRead,
    required String source,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      final QueryOptions options = QueryOptions(
        document: gql(completeChatByInboxIdQuery),
        variables: {
          'inboxId': inboxId,
          'markChatRead': markChatRead,
          'source': source,
        },
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to fetch chat messages',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['completeChatByInboxId'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return CompleteChatResponse.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to fetch chat messages: ${e.toString()}');
    }
  }

  static const String addChatToSocialMediaMutation = """
    mutation addChatToSocialMedia(
      \$file: Upload, 
      \$mediaUrl: String, 
      \$message: String,
      \$source: String!, 
      \$outgoingMessageId: String!, 
      \$failedMessageId: String, 
      \$agentId: ID!, 
      \$customerId: String!, 
      \$pageId: String!, 
      \$accesstoken: String!, 
      \$mainSuperAdminId: ID!, 
      \$inboxId: ID, 
      \$replyId: String
    ) {
      addChatToSocialMedia(
        file: \$file,
        mediaUrl: \$mediaUrl,
        message: \$message,
        source: \$source,
        outgoingMessageId: \$outgoingMessageId,
        failedMessageId: \$failedMessageId,
        agentId: \$agentId,
        pageId: \$pageId,
        customerId: \$customerId,
        accesstoken: \$accesstoken,
        mainSuperAdminId: \$mainSuperAdminId,
        inboxId: \$inboxId,
        replyId: \$replyId
      ) {
        result
        success
        error
        __typename
      }
    }
  """;

  @override
  Future<AddChatResponse> addChatToSocialMedia({
    required String customerId,
    required String pageId,
    String? message,
    required String outgoingMessageId,
    required String accesstoken,
    required String agentId,
    required String mainSuperAdminId,
    String? failedMessageId,
    required String source,
    String? inboxId,
    dynamic file,
    String? mediaUrl,
    String? replyId,
  }) async {
    try {
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      int? mainSuperAdminIdInt;
      mainSuperAdminIdInt = int.tryParse(mainSuperAdminId);

      dynamic uploadFile;
      if (file != null) {
        debugPrint('🚀 [ChatDataSource] Processing file variable. RuntimeType: ${file.runtimeType}');
        if (file is String && file.isNotEmpty) {
          uploadFile = await http.MultipartFile.fromPath('file', file);
          debugPrint('✅ [ChatDataSource] Created MultipartFile from String path');
        } else {
          try {
            final dynamic f = file;
            String? filePath;
            String? fileName;
            try { filePath = f.path; } catch (_) {}
            try { fileName = f.name; } catch (_) {}
            if (filePath != null && filePath.isNotEmpty) {
              uploadFile = await http.MultipartFile.fromPath(
                'file',
                filePath,
                filename: fileName,
              );
              debugPrint('✅ [ChatDataSource] Converted ${file.runtimeType} to MultipartFile. Path: $filePath');
            } else {
              uploadFile = file;
            }
          } catch (e) {
            debugPrint('⚠️ [ChatDataSource] Error converting file: $e');
            uploadFile = file;
          }
        }
      }
    
      final MutationOptions options = MutationOptions(
        document: gql(addChatToSocialMediaMutation),
        fetchPolicy: FetchPolicy.noCache,
        variables: {
          'file': uploadFile,
          'mediaUrl': mediaUrl,
          'message': message,
          'source': source,
          'outgoingMessageId': outgoingMessageId,
          if (failedMessageId != null && failedMessageId.isNotEmpty) 'failedMessageId': failedMessageId,
          'agentId': agentId,
          'pageId': pageId,
          'customerId': customerId,
          'accesstoken': accesstoken,
          'mainSuperAdminId': mainSuperAdminIdInt ?? mainSuperAdminId,
          'inboxId': inboxId,
          'replyId': replyId,
        },
      );

      debugPrint('🚀 [ChatDataSource] Executing mutation with variables: ${options.variables}');
      final QueryResult result = await client.mutate(options).timeout(const Duration(seconds: 120));
      debugPrint('✅ [ChatDataSource] Mutation finished');

      if (result.hasException) {
        debugPrint('❌ [ChatDataSource] GraphQL Exception: ${result.exception}');
        throw ServerFailure(
          result.exception?.graphqlErrors.isNotEmpty == true 
              ? result.exception!.graphqlErrors.first.message 
              : 'Failed to send message',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['addChatToSocialMedia'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      return AddChatResponse.fromJson(responseData);
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to send message: ${e.toString()}');
    }
  }

  static const String salesDoneMutation = """
    mutation salesDone(\$agentId: ID!, \$inboxId: ID!) {
      salesDone(agentId: \$agentId, inboxId: \$inboxId) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<bool> salesDone({
    required String agentId,
    required String inboxId,
  }) async {
    try {
      debugPrint('📞 [ChatDataSource] salesDone called - agentId: $agentId, inboxId: $inboxId');
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      int? agentIdInt;
      agentIdInt = int.tryParse(agentId);
    
      final MutationOptions options = MutationOptions(
        document: gql(salesDoneMutation),
        variables: {
          'agentId': agentIdInt ?? agentId,
          'inboxId': inboxId,
        },
      );

      debugPrint('📤 [ChatDataSource] Sending salesDone mutation...');
      final QueryResult result = await client.mutate(options);
      debugPrint('📥 [ChatDataSource] salesDone response received');

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to mark as sales done',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['salesDone'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        debugPrint('✅ [ChatDataSource] salesDone successful');
        return true;
      } else {
        debugPrint('❌ [ChatDataSource] salesDone failed: ${responseData['error']}');
        throw ServerFailure(responseData['error']?.toString() ?? 'Failed to mark as sales done');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to mark as sales done: ${e.toString()}');
    }
  }

  static const String closeChatMutation = """
    mutation closeChat(\$agentId: ID!, \$inboxId: ID!) {
      closeChat(agentId: \$agentId, inboxId: \$inboxId) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<bool> closeChat({
    required String agentId,
    required String inboxId,
  }) async {
    try {
      debugPrint('📞 [ChatDataSource] closeChat called - agentId: $agentId, inboxId: $inboxId');
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      int? agentIdInt;
      agentIdInt = int.tryParse(agentId);
    
      final MutationOptions options = MutationOptions(
        document: gql(closeChatMutation),
        variables: {
          'agentId': agentIdInt ?? agentId,
          'inboxId': inboxId,
        },
      );

      debugPrint('📤 [ChatDataSource] Sending closeChat mutation...');
      final QueryResult result = await client.mutate(options);
      debugPrint('📥 [ChatDataSource] closeChat response received');

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to close chat',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['closeChat'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        debugPrint('✅ [ChatDataSource] closeChat successful');
        return true;
      } else {
        debugPrint('❌ [ChatDataSource] closeChat failed: ${responseData['error']}');
        throw ServerFailure(responseData['error']?.toString() ?? 'Failed to close chat');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to close chat: ${e.toString()}');
    }
  }

  static const String transferChatMutation = """
    mutation chatTransfer(
      \$inboxId: Int!,
      \$agentId: Int!,
      \$loginAgentName: String!,
      \$transferAgentName: String!
    ) {
      chatTransfer(
        inboxId: \$inboxId,
        agentId: \$agentId,
        loginAgentName: \$loginAgentName,
        transferAgentName: \$transferAgentName
      ) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<bool> transferChat({
    required String inboxId,
    required String agentId,
    required String transferAgentId,
    required String loginAgentName,
    required String transferAgentName,
  }) async {
    try {
      debugPrint('📞 [ChatDataSource] transferChat called - inboxId: $inboxId, agentId: $agentId, transferAgentId: $transferAgentId');
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      int? inboxIdInt = int.tryParse(inboxId);
      int? agentIdInt = int.tryParse(agentId);
      int? transferAgentIdInt = int.tryParse(transferAgentId);

      if (inboxIdInt == null || agentIdInt == null || transferAgentIdInt == null) {
        throw const ServerFailure('Invalid ID format');
      }

      final MutationOptions options = MutationOptions(
        document: gql(transferChatMutation),
        variables: {
          'inboxId': inboxIdInt,
          'agentId': transferAgentIdInt,
          'loginAgentName': loginAgentName,
          'transferAgentName': transferAgentName,
        },
      );

      debugPrint('📤 [ChatDataSource] Sending transferChat mutation...');
      final QueryResult result = await client.mutate(options);
      debugPrint('📥 [ChatDataSource] transferChat response received');

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to transfer chat',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['chatTransfer'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        debugPrint('✅ [ChatDataSource] transferChat successful');
        return true;
      } else {
        debugPrint('❌ [ChatDataSource] transferChat failed: ${responseData['error']}');
        throw ServerFailure(responseData['error']?.toString() ?? 'Failed to transfer chat');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to transfer chat: ${e.toString()}');
    }
  }

  static const String getChatNotesQuery = """
    query getChatNotes(\$inboxId: ID!) {
      getChatNotes(inboxId: \$inboxId)
    }
  """;

  @override
  Future<String?> getChatNotes({
    required String inboxId,
  }) async {
    try {
      debugPrint('📞 [ChatDataSource] getChatNotes called - inboxId: $inboxId');
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      int? inboxIdInt = int.tryParse(inboxId);
      if (inboxIdInt == null) {
        throw const ServerFailure('Invalid inboxId format');
      }

      final QueryOptions options = QueryOptions(
        document: gql(getChatNotesQuery),
        variables: {
          'inboxId': inboxIdInt,
        },
      );

      debugPrint('📤 [ChatDataSource] Sending getChatNotes query...');
      final QueryResult result = await client.query(options);
      debugPrint('📥 [ChatDataSource] getChatNotes response received');

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get chat notes',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final notes = result.data?['getChatNotes'];

      if (notes == null) {
        return null;
      }

      if (notes is String) {
        return notes.isEmpty ? null : notes;
      }

      return null;
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get chat notes: ${e.toString()}');
    }
  }

  static const String updateChatNoteMutation = """
    mutation updatechatnote(\$inboxId: ID!, \$chatnote: String!) {
      updatechatnote(inboxId: \$inboxId, chatnote: \$chatnote) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<bool> updateChatNote({
    required String inboxId,
    required String chatNote,
  }) async {
    try {
      debugPrint('📞 [ChatDataSource] updateChatNote called - inboxId: $inboxId');
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      int? inboxIdInt = int.tryParse(inboxId);
      if (inboxIdInt == null) {
        throw const ServerFailure('Invalid inboxId format');
      }

      final MutationOptions options = MutationOptions(
        document: gql(updateChatNoteMutation),
        variables: {
          'inboxId': inboxIdInt,
          'chatnote': chatNote,
        },
      );

      debugPrint('📤 [ChatDataSource] Sending updateChatNote mutation...');
      final QueryResult result = await client.mutate(options);
      debugPrint('📥 [ChatDataSource] updateChatNote response received');

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to update chat note',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['updatechatnote'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        debugPrint('✅ [ChatDataSource] updateChatNote successful');
        return true;
      } else {
        debugPrint('❌ [ChatDataSource] updateChatNote failed: ${responseData['error']}');
        throw ServerFailure(responseData['error']?.toString() ?? 'Failed to update chat note');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to update chat note: ${e.toString()}');
    }
  }

  static const String getChatLabelsQuery = """
    query getChatLabels(\$inboxId: ID!) {
      getChatLabels(inboxId: \$inboxId)
    }
  """;

  @override
  Future<String?> getChatLabels({
    required String inboxId,
  }) async {
    try {
      debugPrint('📞 [ChatDataSource] getChatLabels called - inboxId: $inboxId');
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      int? inboxIdInt = int.tryParse(inboxId);
      if (inboxIdInt == null) {
        throw const ServerFailure('Invalid inboxId format');
      }

      final QueryOptions options = QueryOptions(
        document: gql(getChatLabelsQuery),
        variables: {
          'inboxId': inboxIdInt,
        },
      );

      debugPrint('📤 [ChatDataSource] Sending getChatLabels query...');
      final QueryResult result = await client.query(options);
      debugPrint('📥 [ChatDataSource] getChatLabels response received');

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to get chat labels',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final labels = result.data?['getChatLabels'];

      if (labels == null) {
        return null;
      }

      if (labels is String) {
        return labels.isEmpty ? null : labels;
      }

      return null;
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to get chat labels: ${e.toString()}');
    }
  }

  static const String addOrUpdateNotificationMutation = """
    mutation addOrUpdateNotification(\$inboxId: ID!, \$read: Boolean, \$dateandtime: String, \$customerName: String, \$customerPicture: String, \$update: Boolean) {
      addOrUpdateNotification(
        inboxId: \$inboxId
        read: \$read
        dateandtime: \$dateandtime
        customerName: \$customerName
        customerPicture: \$customerPicture
        update: \$update
      ) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<bool> addOrUpdateNotification({
    required String inboxId,
    String? dateandtime,
    String? customerName,
    String? customerPicture,
    bool? update,
  }) async {
    try {
      debugPrint('📞 [ChatDataSource] addOrUpdateNotification called - inboxId: $inboxId');
      final accessToken = await HelperFunctions.getAccessToken();
      if (accessToken == null) {
        throw const ServerFailure('No access token found');
      }

      int? inboxIdInt = int.tryParse(inboxId);
      if (inboxIdInt == null) {
        throw const ServerFailure('Invalid inboxId format');
      }

      final Map<String, dynamic> variables = {
        'inboxId': inboxIdInt,
      };

      if (dateandtime != null) {
        variables['dateandtime'] = dateandtime;
      }
      if (customerName != null) {
        variables['customerName'] = customerName;
      }
      if (customerPicture != null) {
        variables['customerPicture'] = customerPicture;
      }
      if (update != null) {
        variables['update'] = update;
      }

      final MutationOptions options = MutationOptions(
        document: gql(addOrUpdateNotificationMutation),
        variables: variables,
      );

      debugPrint('📤 [ChatDataSource] Sending addOrUpdateNotification mutation...');
      final QueryResult result = await client.mutate(options);
      debugPrint('📥 [ChatDataSource] addOrUpdateNotification response received');

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to add or update notification',
        );
      }

      if (result.data == null) {
        throw const ServerFailure('No data received from server');
      }

      final responseData = result.data?['addOrUpdateNotification'];

      if (responseData == null) {
        throw const ServerFailure('Invalid response format');
      }

      if (responseData['success'] == 1 || responseData['success'] == true) {
        debugPrint('✅ [ChatDataSource] addOrUpdateNotification successful');
        return true;
      } else {
        debugPrint('❌ [ChatDataSource] addOrUpdateNotification failed: ${responseData['error']}');
        throw ServerFailure(responseData['error']?.toString() ?? 'Failed to add or update notification');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw ServerFailure('Failed to add or update notification: ${e.toString()}');
    }
  }

  static const String getAllSmsMessagesQuery = """
    query getAllSmsMessages(\$customerId: String!, \$agentId: ID!) {
      getAllSmsMessages(customerId: \$customerId, agentId: \$agentId) {
        customerId
        messageId
        messagetext
        messagetimestamp
        messagetype
        agentId
        phoneNumber
        __typename
      }
    }
  """;

  @override
  Future<List<SmsDetail>> getAllSmsMessages({
    required String customerId,
    required String agentId,
  }) async {
    try {
      final QueryOptions options = QueryOptions(
        document: gql(getAllSmsMessagesQuery),
        variables: {
          'customerId': customerId,
          'agentId': agentId,
        },
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final QueryResult result = await client.query(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to fetch SMS messages',
        );
      }

      final List<dynamic> smsList = result.data?['getAllSmsMessages'] ?? [];
      return smsList.map((item) => SmsDetail.fromJson(item)).toList();
    } catch (e) {
      throw ServerFailure('Failed to fetch SMS messages: ${e.toString()}');
    }
  }

  static const String addchattoTwilioMutation = """
    mutation addchattoTwilio(\$agentId: ID, \$messagetext: String!, \$number: String!, \$customerId: String!, \$accountSID: String!, \$authToken: String!, \$twilioNumber: String!) {
      addchattoTwilio(
        agentId: \$agentId
        messagetext: \$messagetext
        number: \$number
        customerId: \$customerId
        accountSID: \$accountSID
        authToken: \$authToken
        twilioNumber: \$twilioNumber
      ) {
        success
        error
        result
        __typename
      }
    }
  """;

  @override
  Future<AddChatResponse> addchattoTwilio({
    required String agentId,
    required String messagetext,
    required String number,
    required String customerId,
    required String accountSID,
    required String authToken,
    required String twilioNumber,
  }) async {
    try {
      final MutationOptions options = MutationOptions(
        document: gql(addchattoTwilioMutation),
        variables: {
          'agentId': agentId,
          'messagetext': messagetext,
          'number': number,
          'customerId': customerId,
          'accountSID': accountSID,
          'authToken': authToken,
          'twilioNumber': twilioNumber,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        throw ServerFailure(
          result.exception?.graphqlErrors.first.message ?? 'Failed to send SMS',
        );
      }

      return AddChatResponse.fromJson(result.data?['addchattoTwilio'] ?? {});
    } catch (e) {
      throw ServerFailure('Failed to send SMS: ${e.toString()}');
    }
  }
}