import 'package:flutter/material.dart';
import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../data/models/chat_detail_model.dart';
import '../../domain/repositories/chat_repository.dart';
import 'chat_subscription_provider.dart';

class AllChatsProvider extends ChangeNotifier {
  final ChatRepository chatRepository;
  final ChatSubscriptionProvider subscriptionProvider;

  AllChatsProvider({
    required this.chatRepository,
    required this.subscriptionProvider,
  }) {
    subscriptionProvider.addListener(_handleSubscriptionUpdate);
  }

  List<ChatDetail> _chats = [];
  bool _isLoading = false;
  String? _error;
  String? _agentId;
  String? _nextCursor;
  bool _hasNextPage = false;
  String _selectedSource = 'all';
  String _searchQuery = '';

  List<ChatDetail> get chats => _chats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedSource => _selectedSource;
  bool get hasNextPage => _hasNextPage;
  String get searchQuery => _searchQuery;

  void setAgentId(String? id) {
    _agentId = id;
  }

  void setSelectedSource(String source) {
    if (_selectedSource == source) return;
    _selectedSource = source;
    loadChats(reset: true);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    loadChats(reset: true);
  }

  Future<void> loadChats({bool reset = true, bool silent = false}) async {
    if (_agentId == null) return;

    if (!silent) {
      _isLoading = true;
      _error = null;
      if (reset) {
        _chats = [];
        _nextCursor = null;
      }
      notifyListeners();
    }

    final result = await chatRepository.getLastChatBySourceWithPagination(
      source: _selectedSource,
      agentId: _agentId!,
      limit: 15,
      cursor: reset ? null : _nextCursor,
      query: _searchQuery,
      filter: '',
    );

    result.fold(
      (failure) {
        if (!silent) {
          _error = _mapFailureToMessage(failure);
          _isLoading = false;
          notifyListeners();
        }
      },
      (response) {
        if (reset) {
          _chats = response.chatDetails;
        } else {
          _chats.addAll(response.chatDetails);
        }
        _nextCursor = response.nextCursor;
        _hasNextPage = response.hasNextPage;
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void _handleSubscriptionUpdate() {
    final newChats = subscriptionProvider.newChats;
    final inboxUpdate = subscriptionProvider.latestInboxUpdate;
    final latestMessage = subscriptionProvider.latestChatMessage;

    bool changed = false;

    // 1) New inboxes
    if (newChats.isNotEmpty) {
      for (var newChat in newChats) {
        if (!_matchesSourceFilter(newChat)) continue;

        final index = _chats.indexWhere((chat) => chat.id == newChat.id);
        if (index == -1) {
          _chats.insert(0, newChat);
        } else {
          _chats[index] = newChat;
          final updated = _chats.removeAt(index);
          _chats.insert(0, updated);
        }
        changed = true;
      }
      subscriptionProvider.clearNewChats();
    }

    // 2) Inbox detail changed
    if (inboxUpdate != null) {
      final inboxId = inboxUpdate['inboxId']?.toString();
      if (inboxId != null) {
        final chatIndex = _chats.indexWhere((chat) => chat.id == inboxId);
        if (chatIndex != -1) {
          final existingChat = _chats[chatIndex];
          _chats[chatIndex] = ChatDetail(
            id: existingChat.id,
            source: existingChat.source,
            messagetimestamp: inboxUpdate['messagetimestamp']?.toString() ?? existingChat.messagetimestamp,
            customerName: existingChat.customerName,
            customerPicture: existingChat.customerPicture,
            read: inboxUpdate['read'] is int
                ? inboxUpdate['read']
                : (inboxUpdate['read'] == '1' || inboxUpdate['read'] == true ? 1 : 0),
            chatorder: existingChat.chatorder,
            salesDone: existingChat.salesDone,
             customerId: existingChat.customerId,
            pageId: existingChat.pageId,
            pageName: existingChat.pageName,
            accesstoken: existingChat.accesstoken,
            agentId: existingChat.agentId,
            messagetext: inboxUpdate['messagetext']?.toString() ?? existingChat.messagetext,
            messageId: inboxUpdate['messageId']?.toString() ?? existingChat.messageId,
            labels: existingChat.labels,
          );
          final updated = _chats.removeAt(chatIndex);
          _chats.insert(0, updated);
          changed = true;
        }
      }
      subscriptionProvider.clearLatestInboxUpdate();
    }

    // 3) New message
    if (latestMessage != null) {
      String? inboxId = latestMessage['inbox_id']?.toString();
      int chatIndex = -1;
      if (inboxId != null && inboxId.isNotEmpty) {
        chatIndex = _chats.indexWhere((chat) => chat.id == inboxId);
      }

      if (chatIndex != -1) {
        final existingChat = _chats[chatIndex];
        _chats[chatIndex] = ChatDetail(
          id: existingChat.id,
          source: existingChat.source,
          messagetimestamp: latestMessage['messagetimestamp']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
          customerName: existingChat.customerName,
          customerPicture: existingChat.customerPicture,
          read: 0,
          chatorder: existingChat.chatorder,
          salesDone: existingChat.salesDone,
          customerId: existingChat.customerId,
          pageId: existingChat.pageId,
          pageName: existingChat.pageName,
          accesstoken: existingChat.accesstoken,
          agentId: existingChat.agentId,
          messagetext: latestMessage['messagetext']?.toString() ?? existingChat.messagetext,
          messageId: latestMessage['messageId']?.toString() ?? existingChat.messageId,
          labels: existingChat.labels,
        );
        final updated = _chats.removeAt(chatIndex);
        _chats.insert(0, updated);
        changed = true;
      }
      subscriptionProvider.clearLatestChatMessage();
    }

    if (changed) {
      notifyListeners();
    }
  }

  bool _matchesSourceFilter(ChatDetail chat) {
    if (_selectedSource == 'all') return true;
    return (chat.source).toLowerCase() == _selectedSource.toLowerCase();
  }

  String _mapFailureToMessage(Failure failure) {
    if (failure is NetworkFailure) return 'No internet connection';
    if (failure is ServerFailure) return failure.message;
    return 'An unexpected error occurred';
  }

  @override
  void dispose() {
    subscriptionProvider.removeListener(_handleSubscriptionUpdate);
    super.dispose();
  }
}
