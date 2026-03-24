import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../datasources/chat_remote_datasource.dart';
import '../models/chat_detail_model.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ChatRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, ChatListResponse>> getLastChatBySourceWithPagination({
    required String source,
    required String agentId,
    int? limit,
    String? cursor,
    String? query,
    String? filter,
    String? searchInboxId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getLastChatBySourceWithPagination(
          source: source,
          agentId: agentId,
          limit: limit,
          cursor: cursor,
          query: query,
          filter: filter,
          searchInboxId: searchInboxId,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, CompleteChatResponse>> getCompleteChatByInboxId({
    required String inboxId,
    required bool markChatRead,
    required String source,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getCompleteChatByInboxId(
          inboxId: inboxId,
          markChatRead: markChatRead,
          source: source,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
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
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.addChatToSocialMedia(
          customerId: customerId,
          pageId: pageId,
          message: message,
          outgoingMessageId: outgoingMessageId,
          accesstoken: accesstoken,
          agentId: agentId,
          mainSuperAdminId: mainSuperAdminId,
          failedMessageId: failedMessageId,
          source: source,
          inboxId: inboxId,
          file: file,
          mediaUrl: mediaUrl,
          replyId: replyId,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> salesDone({
    required String agentId,
    required String inboxId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.salesDone(
          agentId: agentId,
          inboxId: inboxId,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> closeChat({
    required String agentId,
    required String inboxId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.closeChat(
          agentId: agentId,
          inboxId: inboxId,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> transferChat({
    required String inboxId,
    required String agentId,
    required String transferAgentId,
    required String loginAgentName,
    required String transferAgentName,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.transferChat(
          inboxId: inboxId,
          agentId: agentId,
          transferAgentId: transferAgentId,
          loginAgentName: loginAgentName,
          transferAgentName: transferAgentName,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, String?>> getChatNotes({
    required String inboxId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getChatNotes(
          inboxId: inboxId,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> updateChatNote({
    required String inboxId,
    required String chatNote,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.updateChatNote(
          inboxId: inboxId,
          chatNote: chatNote,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, String?>> getChatLabels({
    required String inboxId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getChatLabels(
          inboxId: inboxId,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, bool>> addOrUpdateNotification({
    required String inboxId,
    String? dateandtime,
    String? customerName,
    String? customerPicture,
    bool? update,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.addOrUpdateNotification(
          inboxId: inboxId,
          dateandtime: dateandtime,
          customerName: customerName,
          customerPicture: customerPicture,
          update: update,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<SmsDetail>>> getAllSmsMessages({
    required String customerId,
    required String agentId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getAllSmsMessages(
          customerId: customerId,
          agentId: agentId,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, AddChatResponse>> addchattoTwilio({
    required String agentId,
    required String messagetext,
    required String number,
    required String customerId,
    required String accountSID,
    required String authToken,
    required String twilioNumber,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.addchattoTwilio(
          agentId: agentId,
          messagetext: messagetext,
          number: number,
          customerId: customerId,
          accountSID: accountSID,
          authToken: authToken,
          twilioNumber: twilioNumber,
        );
        return Right(result);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}
