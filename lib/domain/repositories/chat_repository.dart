import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../data/models/chat_detail_model.dart';

abstract class ChatRepository {
  Future<Either<Failure, ChatListResponse>> getLastChatBySourceWithPagination({
    required String source,
    required String agentId,
    int? limit,
    String? cursor,
    String? query,
    String? filter,
    String? searchInboxId,
  });

  Future<Either<Failure, CompleteChatResponse>> getCompleteChatByInboxId({
    required String inboxId,
    required bool markChatRead,
    required String source,
  });

  Future<Either<Failure, AddChatResponse>> addChatToSocialMedia({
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

  Future<Either<Failure, bool>> salesDone({
    required String agentId,
    required String inboxId,
  });

  Future<Either<Failure, bool>> closeChat({
    required String agentId,
    required String inboxId,
  });

  Future<Either<Failure, bool>> transferChat({
    required String inboxId,
    required String agentId,
    required String transferAgentId,
    required String loginAgentName,
    required String transferAgentName,
  });

  Future<Either<Failure, String?>> getChatNotes({
    required String inboxId,
  });

  Future<Either<Failure, bool>> updateChatNote({
    required String inboxId,
    required String chatNote,
  });

  Future<Either<Failure, String?>> getChatLabels({
    required String inboxId,
  });

  Future<Either<Failure, bool>> addOrUpdateNotification({
    required String inboxId,
    String? dateandtime,
    String? customerName,
    String? customerPicture,
    bool? update,
  });

  Future<Either<Failure, List<SmsDetail>>> getAllSmsMessages({
    required String customerId,
    required String agentId,
  });

  Future<Either<Failure, AddChatResponse>> addchattoTwilio({
    required String agentId,
    required String messagetext,
    required String number,
    required String customerId,
    required String accountSID,
    required String authToken,
    required String twilioNumber,
  });
}
