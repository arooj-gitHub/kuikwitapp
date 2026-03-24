import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import '../../core/graphql/client.dart';
import '../../core/graphql/subscription.dart';
import '../../core/services/chat_subscription_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/utils/helper_functions.dart';
import '../../data/models/chat_detail_model.dart';

class ChatSubscriptionProvider extends ChangeNotifier {
  static String? currentActiveChatId;

  final ChatSubscriptionService _subscriptionService;
  StreamSubscription<Map<String, dynamic>>? _subscription;

  // 🔹 GraphQL client + subscription handle
  GraphQLClient? _client;
  StreamSubscription<QueryResult>? _inboxAddedSub;

  bool _isAvailable = false;
  bool _isConnected = false;
  String? _error;
  final List<ChatDetail> _newChats = [];

  Map<String, dynamic>? _latestInboxUpdate;
  Map<String, dynamic>? _latestChatMessage;

  String? _agentId;

  ChatSubscriptionProvider(this._subscriptionService);

  bool get isAvailable => _isAvailable;
  bool get isConnected => _isConnected;
  String? get error => _error;
  List<ChatDetail> get newChats => _newChats;
  Map<String, dynamic>? get latestInboxUpdate => _latestInboxUpdate;
  Map<String, dynamic>? get latestChatMessage => _latestChatMessage;
  String? get agentId => _agentId;

  Future<void> setAvailable(bool available) async {
    _isAvailable = available;
    notifyListeners();

    // Always ensure connection is active and subscriptions are fresh
    await _connectAndSubscribe();
  }

  Future<void> _connectAndSubscribe() async {
    debugPrint('🔌 [SubscriptionProvider] _connectAndSubscribe() called');

    try {
      final userData = await HelperFunctions.getUserData();
      if (userData == null) {
        _error = 'User data not found';
        notifyListeners();
        return;
      }

      final userId = userData['id']?.toString() ?? userData['agentId']?.toString();
      final mainSuperAdminId = userData['mainSuperAdminId']?.toString() ?? userId;

      if (userId == null || mainSuperAdminId == null) {
        _error = 'User ID or mainSuperAdminId not found';
        notifyListeners();
        return;
      }

      _agentId = userId;

      // ---------------------------------------------
      // Connect to WebSocket service for events
      // ---------------------------------------------
      await _subscriptionService.connect(
        userId: userId,
        mainSuperAdminId: mainSuperAdminId,
      );

      _subscription?.cancel();
      _subscription = _subscriptionService.stream?.listen(
        (data) {
          _handleSubscriptionData(data);
        },
        onError: (error) {
          debugPrint('❌ [SubscriptionProvider] Stream error: $error');
          _error = error.toString();
          _isConnected = false;
          notifyListeners();
        },
      );

      // Initial subscription
      await _subscribeToAll();

      _isConnected = true;
      _error = null;
      notifyListeners();
    } catch (e, st) {
      debugPrint('❌ [SubscriptionProvider] Error in _connectAndSubscribe: $e\n$st');
      _error = e.toString();
      _isConnected = false;
      notifyListeners();
    }
  }

  Future<void> _subscribeToAll() async {
    debugPrint('📤 [SubscriptionProvider] Registering all GraphQL subscriptions...');
    try {
      await _subscriptionService.subscribeToChats();
      await _subscriptionService.subscribeToChatDetailAdded();
      await _subscriptionService.subscribeToDeliveryStatus();
      await _subscriptionService.subscribeToReceiptReadStatus();
      await _subscriptionService.subscribeToInboxDetailChanged();
      debugPrint('✅ [SubscriptionProvider] All subscriptions registered');
    } catch (e) {
      debugPrint('⚠️ [SubscriptionProvider] Failed to register subscriptions: $e');
    }
  }

  Stream<Map<String, dynamic>>? get subscriptionStream => _subscriptionService.stream;

  void _handleSubscriptionData(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    debugPrint('🔍 [SubscriptionProvider] Received event type: $type');
    
    if (type == 'connected') {
      debugPrint('🔄 [SubscriptionProvider] Re-connected! Re-subscribing...');
      _subscribeToAll();
      _isConnected = true;
      notifyListeners();
      return;
    }

    if (type == 'chat_detail_added') {
      _latestChatMessage = data['data'];
      notifyListeners();

      final msgData = data['data'] as Map<String, dynamic>?;
      if (msgData != null) {
        final messagetype = msgData['messagetype']?.toString() ?? '';
        final inboxId = msgData['inbox_id']?.toString() ?? '';
        final senderName = msgData['customerName']?.toString() ?? 
                           msgData['senderName']?.toString() ?? 
                           msgData['username']?.toString() ?? 
                           'Customer';
        final messagetext = msgData['messagetext']?.toString() ?? '';

        if (messagetype == 'incoming' && currentActiveChatId != inboxId) {
          NotificationService().showLocalNotification(
            title: senderName,
            body: messagetext,
            payload: {'chatId': inboxId},
          );
        }
      }
    } else if (type == 'inbox_detail_changed') {
      _latestInboxUpdate = data['data'];
      notifyListeners();
    } else if (type == 'chat_update') {
      final map = Map<String, dynamic>.from(data['data'] as Map);
      
      // Filter by agent (like React)
      final eventAgentId = map['agentId']?.toString();
      if (_agentId != null && eventAgentId != null && eventAgentId != _agentId) {
        return;
      }

      // Align with web: id = inboxId for list
      if (map['inboxId'] != null) {
        map['id'] = map['inboxId'].toString();
      }

      final chat = ChatDetail.fromJson(map);
      _newChats.insert(0, chat);
      _latestInboxUpdate = map;
      notifyListeners();

      // Show local notification for new inbound chat
      if (chat.agentId == _agentId && currentActiveChatId != chat.id) {
        NotificationService().showLocalNotification(
          title: chat.customerName,
          body: chat.messagetext ?? 'Sent you a message',
          payload: {'chatId': chat.id},
        );
      }
    }
  }

  Future<void> _disconnect() async {
    await _inboxAddedSub?.cancel();
    _inboxAddedSub = null;

    _subscription?.cancel();
    _subscription = null;

    await _subscriptionService.disconnect();
    _isConnected = false;
    notifyListeners();
  }

  void clearNewChats() {
    _newChats.clear();
    notifyListeners();
  }

  void clearLatestInboxUpdate() {
    _latestInboxUpdate = null;
  }

  void clearLatestChatMessage() {
    _latestChatMessage = null;
  }

  @override
  void dispose() {
    _inboxAddedSub?.cancel();
    _subscription?.cancel();
    _subscriptionService.dispose();
    super.dispose();
  }
}