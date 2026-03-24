
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/chat_detail_model.dart';
import '../../core/errors/failures.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../../core/utils/helper_functions.dart';
import '../../core/services/fcm_sender_service.dart';

class ChatRoomProvider extends ChangeNotifier {
  final ChatRepository _chatRepository;
  final NotificationRepository _notificationRepository;
  final String inboxId;
  final String source;
  final String? customerName;
  final String? customerId;
  final String? pageId;
  final String? accesstoken;

  ChatRoomProvider({
    required ChatRepository chatRepository,
    required NotificationRepository notificationRepository,
    required this.inboxId,
    required this.source,
    this.customerName,
    this.customerId,
    this.pageId,
    this.accesstoken,
  })  : _chatRepository = chatRepository,
        _notificationRepository = notificationRepository;

  List<ChatMessage> _messages = [];
  List<ChatMessage> _filteredMessages = [];
  bool _isLoading = false;
  bool _isSending = false;
  String? _error;
  String? _agentId;
  String? _mainSuperAdminId;
  String? _loginAgentName;
  bool _isSalesDone = false;
  ChatMessage? _replyToMessage;

  // Getters
  List<ChatMessage> get messages => _messages;
  List<ChatMessage> get filteredMessages => _filteredMessages;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get error => _error;
  String? get agentId => _agentId;
  String? get mainSuperAdminId => _mainSuperAdminId;
  String? get loginAgentName => _loginAgentName;
  bool get isSalesDone => _isSalesDone;
  ChatMessage? get replyToMessage => _replyToMessage;

  void setReplyMessage(ChatMessage? message) {
    _replyToMessage = message;
    notifyListeners();
  }

  Future<void> init(String initialSalesDone) async {
    _isSalesDone = initialSalesDone.isNotEmpty;
    await _loadUserData();
    await loadChatMessages();
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      _agentId = userData['id']?.toString() ?? userData['agentId']?.toString();
      _mainSuperAdminId = userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString();
      _loginAgentName = userData['name']?.toString() ?? userData['username']?.toString() ?? 'Unknown';
      notifyListeners();
    }
  }

  Future<void> loadChatMessages({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    final result = await _chatRepository.getCompleteChatByInboxId(
      inboxId: inboxId,
      markChatRead: true,
      source: source,
    );

    result.fold(
      (failure) {
        if (!silent) _error = _mapFailureToMessage(failure);
        debugPrint('❌ Error loading chat: $failure');
      },
      (response) {
        // Sort messages by timestamp descending
        final reversedChats = response.chats.reversed.toList();
        
        if (!listEquals(_messages, reversedChats)) {
          _messages = reversedChats;
          _filteredMessages = List.from(_messages);
        }
      },
    );

    if (!silent) {
      _isLoading = false;
      notifyListeners();
    }
  }


  void filterMessages(String query) {
    if (query.isEmpty) {
      _filteredMessages = List.from(_messages);
    } else {
      _filteredMessages = _messages.where((m) {
        return m.messagetext?.toLowerCase().contains(query.toLowerCase()) ?? false;
      }).toList();
    }
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || _isSending) return;
    if (_agentId == null || _mainSuperAdminId == null || customerId == null || pageId == null || accesstoken == null) return;

    final messageText = text.trim();
    final outgoingMessageId = const Uuid().v4();
    _isSending = true;
    notifyListeners();

    // Optimistic UI update
    final tempId = 'temp_$outgoingMessageId';
    final tempMessage = ChatMessage(
      id: tempId,
      messagetimestamp: DateTime.now().millisecondsSinceEpoch.toString(),
      messagetype: 'outgoing',
      agentId: _agentId!,
      inbox_id: inboxId,
      success: 'pending',
      messagetext: messageText,
      messageId: outgoingMessageId,
    );

    _messages.insert(0, tempMessage);
    _filteredMessages = List.from(_messages);
    notifyListeners();

    // 🔹 Add reply context if any
    final replyId = _replyToMessage?.id;
    final replyText = _replyToMessage?.messagetext;

    final result = await _chatRepository.addChatToSocialMedia(
      customerId: customerId!,
      pageId: pageId!,
      message: messageText,
      outgoingMessageId: outgoingMessageId,
      accesstoken: accesstoken!,
      agentId: _agentId!,
      mainSuperAdminId: _mainSuperAdminId!,
      source: source,
      inboxId: inboxId,
      // If repository supports reply to message id, add it here
    );

    result.fold(
      (failure) {
        debugPrint('❌ Error sending message: $failure');
        final index = _messages.indexWhere((m) => m.id == tempId);
        if (index != -1) {
          _messages[index] = _messages[index].copyWith(success: 'failed');
          _filteredMessages = List.from(_messages);
        }
      },
      (response) {
        if (response.success == 1) {
          // Clear reply after send
          setReplyMessage(null);
          
          // Update optimistic message
          final index = _messages.indexWhere((m) => m.id == tempId);
          if (index != -1) {
            _messages[index] = _messages[index].copyWith(success: 'sent');
            _filteredMessages = List.from(_messages);
          }
        } else {
          final index = _messages.indexWhere((m) => m.id == tempId);
          if (index != -1) {
            _messages[index] = _messages[index].copyWith(success: 'failed');
            _filteredMessages = List.from(_messages);
          }
        }
      },
    );

    _isSending = false;
    notifyListeners();
    // Delayed reload to sync with backend
    Future.delayed(const Duration(seconds: 2), () => loadChatMessages(silent: true));
  }

  Future<void> sendMediaMessage({
    required dynamic file,
    required String type,
  }) async {
    if (_agentId == null || customerId == null || pageId == null || accesstoken == null) return;

    final outgoingMessageId = const Uuid().v4();
    _isSending = true;
    notifyListeners();

    // Optimistic UI update
    final tempId = 'temp_$outgoingMessageId';
    String? filePath;
    try { filePath = file.path; } catch (_) {}
    
    final tempMessage = ChatMessage(
      id: tempId,
      messagetimestamp: DateTime.now().millisecondsSinceEpoch.toString(),
      messagetype: 'outgoing',
      agentId: _agentId!,
      inbox_id: inboxId,
      success: 'pending',
      messagetext: '',
      messageId: outgoingMessageId,
      mediatype: type == 'camera' ? 'image' : type,
      file: filePath, // Show local path while uploading
    );

    _messages.insert(0, tempMessage);
    _filteredMessages = List.from(_messages);
    notifyListeners();

    final result = await _chatRepository.addChatToSocialMedia(
      customerId: customerId!,
      pageId: pageId!,
      message: '',
      outgoingMessageId: outgoingMessageId,
      accesstoken: accesstoken!,
      agentId: _agentId!,
      mainSuperAdminId: _mainSuperAdminId!,
      source: source,
      inboxId: inboxId,
      file: file,
    );

    result.fold(
      (failure) {
        debugPrint('❌ Error sending media message: $failure');
        final index = _messages.indexWhere((m) => m.id == tempId);
        if (index != -1) {
          _messages[index] = _messages[index].copyWith(success: 'failed');
          _filteredMessages = List.from(_messages);
        }
      },
      (response) {
        if (response.success == 1) {
          final index = _messages.indexWhere((m) => m.id == tempId);
          if (index != -1) {
            _messages[index] = _messages[index].copyWith(success: 'sent');
            _filteredMessages = List.from(_messages);
          }
          loadChatMessages(silent: true);
        } else {
          final index = _messages.indexWhere((m) => m.id == tempId);
          if (index != -1) {
            _messages[index] = _messages[index].copyWith(success: 'failed');
            _filteredMessages = List.from(_messages);
          }
        }
      },
    );

    _isSending = false;
    notifyListeners();
  }

  Future<bool> moveToDone() async {
    if (_agentId == null) return false;

    _isLoading = true;
    notifyListeners();

    final result = await _chatRepository.closeChat(
      agentId: _agentId!,
      inboxId: inboxId,
    );

    return result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        if (success) {
          _sendNotificationToAdmin(
            title: 'Chat Closed',
            body: 'Agent $_loginAgentName closed the chat with ${customerName ?? 'customer'}',
            type: 'chat_closed',
          );
          addSystemMessage('Chat closed', 'system_chat_closed');
        }
        _isLoading = false;
        notifyListeners();
        return success;
      },
    );
  }

  Future<bool> markAsSalesDone() async {
    if (_agentId == null) return false;

    _isLoading = true;
    notifyListeners();

    final result = await _chatRepository.salesDone(
      agentId: _agentId!,
      inboxId: inboxId,
    );

    return result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        if (success) {
          _isSalesDone = true;
          _sendNotificationToAdmin(
            title: 'Sale Done',
            body: 'Agent $_loginAgentName marked a sale as done for ${customerName ?? 'customer'}',
            type: 'sales_done',
          );
          addSystemMessage('Marked as sales done', 'system_sales_done');
        }
        _isLoading = false;
        notifyListeners();
        return success;
      },
    );
  }

  void addSystemMessage(String text, String type) {
    final systemMessage = ChatMessage(
      id: 'system_${const Uuid().v4()}',
      messagetimestamp: DateTime.now().millisecondsSinceEpoch.toString(),
      messagetype: type,
      agentId: _agentId ?? '',
      inbox_id: inboxId,
      success: 'sent',
      messagetext: text,
      messageId: const Uuid().v4(),
    );

    _messages.insert(0, systemMessage);
    _filteredMessages = List.from(_messages);
    notifyListeners();
  }

  void _sendNotificationToAdmin({
    required String title,
    required String body,
    required String type,
  }) async {
    try {
      if (_mainSuperAdminId != null && _mainSuperAdminId != _agentId) {
        await _notificationRepository.sendNotification(
          userId: _mainSuperAdminId!,
          title: title,
          body: body,
          data: {
            'type': type,
            'inboxId': inboxId,
            'customerName': customerName ?? '',
          },
        );
      }
    } catch (e) {
      debugPrint('⚠️ [ChatRoomProvider] Notification error: $e');
    }
  }

  void handleSubscriptionEvent(String type, Map<String, dynamic>? eventData) {
    debugPrint('📨 [ChatRoomProvider] Handling event: $type');
    
    if (type == 'chat_detail_added' && eventData != null) {
      final inboxIdStr = eventData['inbox_id']?.toString();
      debugPrint('📨 [ChatRoomProvider] Message for inbox: $inboxIdStr (Current: $inboxId)');
      
      if (inboxIdStr == inboxId) {
        final message = ChatMessage.fromJson(eventData);
        final isDuplicate = _messages.any((m) {
          // Compare by real database ID if both have it
          if (m.id.isNotEmpty && message.id.isNotEmpty && m.id != 'temp_') {
            return m.id == message.id;
          }
          // Fallback to messageId (UUID from server/client)
          if (m.messageId != null && message.messageId != null && m.messageId!.isNotEmpty) {
            return m.messageId == message.messageId;
          }
          return false;
        });
        
        if (!isDuplicate) {
          debugPrint('📨 [ChatRoomProvider] Adding new message to list');
          _messages.insert(0, message);
          _filteredMessages = List.from(_messages);
          notifyListeners();
        } else {
          debugPrint('📨 [ChatRoomProvider] Skipping duplicate/pending message');
        }
      }
    } else if (type == 'receipt_read_status_changed' && eventData != null) {
      final inboxIdStr = eventData['inboxId']?.toString();
      final readTimestamp = eventData['receiptreadtimestamp']?.toString();

      if (inboxIdStr == inboxId && readTimestamp != null) {
        bool updated = false;
        for (int i = 0; i < _messages.length; i++) {
          if (_messages[i].messagetype == 'outgoing' &&
              (_messages[i].receiptreadtimestamp == null || _messages[i].receiptreadtimestamp!.isEmpty)) {
            _messages[i] = _messages[i].copyWith(receiptreadtimestamp: readTimestamp);
            updated = true;
          }
        }
        if (updated) {
          _filteredMessages = List.from(_messages);
          notifyListeners();
        }
      }
    } else if (type == 'delivery_status_changed' && eventData != null) {
      final inboxIdStr = eventData['inboxId']?.toString();
      final deliveryTimestamp = eventData['deliverytimestamp']?.toString();
      final messageId = eventData['messageId']?.toString();

      if (inboxIdStr == inboxId && deliveryTimestamp != null) {
        bool updated = false;
        for (int i = 0; i < _messages.length; i++) {
          if ((_messages[i].id == messageId || _messages[i].messageId == messageId) && 
              (_messages[i].deliverytimestamp == null || _messages[i].deliverytimestamp!.isEmpty)) {
            _messages[i] = _messages[i].copyWith(deliverytimestamp: deliveryTimestamp);
            updated = true;
          }
        }
        if (updated) {
          _filteredMessages = List.from(_messages);
          notifyListeners();
        }
      }
    }
  }

  String _mapFailureToMessage(dynamic failure) {
    if (failure is ServerFailure) return failure.message;
    if (failure is NetworkFailure) return 'No internet connection';
    return 'An unexpected error occurred';
  }

  @override
  void dispose() {
    super.dispose();
  }
}
