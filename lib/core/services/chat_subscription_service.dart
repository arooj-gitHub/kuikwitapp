import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../presentation/helper_function.dart';
import '../graphql/subscription.dart';

class ChatSubscriptionService {
  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _controller;
  bool _isConnected = false;
  String? _userId;
  String? _mainSuperAdminId;
  Timer? _reconnectTimer;
  bool _shouldReconnect = false;
  Completer<void>? _connectionCompleter; // waits for connection_ack

  Stream<Map<String, dynamic>>? get stream => _controller?.stream;

  bool get isConnected => _isConnected;

  Future<void> connect({
    required String userId,
    required String mainSuperAdminId,
  }) async {
    if (_isConnected && _userId == userId && _mainSuperAdminId == mainSuperAdminId) {
      return;
    }

    // If a connection is already in progress, wait for it
    if (_connectionCompleter != null && !_connectionCompleter!.isCompleted) {
      await _connectionCompleter!.future;
      return;
    }

    _userId = userId;
    _mainSuperAdminId = mainSuperAdminId;
    _shouldReconnect = true;
    _controller ??= StreamController<Map<String, dynamic>>.broadcast();

    await _connect();
  }

  Future<void> _connect() async {
    try {
      await disconnect(); // ensure clean state

      _connectionCompleter = Completer<void>();

      final uri = Uri.parse('wss://app.kuikwit.com:8081/subscriptions');
      final token = await HelperFunctions.getAccessToken();

      _channel = WebSocketChannel.connect(
        uri,
        protocols: ['graphql-transport-ws'], // new protocol
      );
      _controller ??= StreamController<Map<String, dynamic>>.broadcast();

      final initMessage = {
        'type': 'connection_init',
        'payload': token != null ? {'Authorization': 'Bearer $token'} : {},
      };
      _channel!.sink.add(jsonEncode(initMessage));

      _channel!.stream.listen(
            (message) {
          try {
            final decoded = jsonDecode(message.toString());
            if (decoded is Map<String, dynamic>) _handleMessage(decoded);
          } catch (e) {
            debugPrint('❌ Error parsing message: $e');
          }
        },
        onError: (error) {
          _isConnected = false;
          if (_connectionCompleter != null && !_connectionCompleter!.isCompleted) {
            _safeCompleteError(_connectionCompleter!, error);
          }
          _controller?.add({'type': 'error', 'error': error.toString()});
          _scheduleReconnect();
        },
        onDone: () {
          _isConnected = false;
          if (_connectionCompleter != null && !_connectionCompleter!.isCompleted) {
            _safeCompleteError(_connectionCompleter!, 'Connection closed');
          }
          _controller?.add({'type': 'disconnected'});
          if (_shouldReconnect) _scheduleReconnect();
        },
        cancelOnError: false,
      );

      // Wait for connection_ack from server
      await _connectionCompleter!.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw TimeoutException('Connection ack timeout'),
      );
    } catch (e) {
      _isConnected = false;
      _controller?.add({'type': 'error', 'error': e.toString()});
      _scheduleReconnect();
      rethrow;
    }
  }

  void _handleMessage(Map<String, dynamic> data) {
    final type = data['type'] as String?;

    // Old keepalive alias
    if (type == 'ka') return;

    // graphql-transport-ws keepalive
    if (type == 'ping') {
      _channel?.sink.add(jsonEncode({'type': 'pong'}));
      return;
    }

    if (type != 'ka' && type != 'pong') {
      debugPrint('📡 [WS] Incoming event type: $type');
    }

    switch (type) {
      case 'connection_ack':
        _isConnected = true;
        if (_connectionCompleter != null && !_connectionCompleter!.isCompleted) {
          _safeComplete(_connectionCompleter!);
        }
        _controller?.add({'type': 'connected'});
        break;

      case 'next': // main data frame
      case 'data': // kept for compatibility
        final payload = data['payload'] as Map<String, dynamic>? ?? {};
        final payloadData = payload['data'] as Map<String, dynamic>? ?? {};

        if (payloadData['inboxdetailadded'] != null) {
          _controller?.add({
            'type': 'chat_update',
            'data': Map<String, dynamic>.from(payloadData['inboxdetailadded']),
          });
        }
        if (payloadData['inboxdetailchanged'] != null) {
          _controller?.add({
            'type': 'inbox_detail_changed',
            'data': Map<String, dynamic>.from(payloadData['inboxdetailchanged']),
          });
        }
        if (payloadData['chatdetailadded'] != null) {
          _controller?.add({
            'type': 'chat_detail_added',
            'data': Map<String, dynamic>.from(payloadData['chatdetailadded']),
          });
        }
        if (payloadData['deliverystatuschanged'] != null) {
          _controller?.add({
            'type': 'delivery_status_changed',
            'data': Map<String, dynamic>.from(payloadData['deliverystatuschanged']),
          });
        }
        if (payloadData['receiptreadstatuschanged'] != null) {
          _controller?.add({
            'type': 'receipt_read_status_changed',
            'data': Map<String, dynamic>.from(payloadData['receiptreadstatuschanged']),
          });
        }
        break;

      case 'complete':
        _controller?.add({'type': 'subscription_completed', 'id': data['id']});
        break;

      case 'error':
        _controller?.add({
          'type': 'error',
          'error': data['payload']?.toString() ?? 'Unknown error',
        });
        break;

      default:
        _controller?.add(data);
    }
  }

  void _scheduleReconnect() {
    if (!_shouldReconnect) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 15), () {
      if (_shouldReconnect && !_isConnected) _connect();
    });
  }

  Future<void> disconnect() async {
    _shouldReconnect = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    if (_connectionCompleter != null && !_connectionCompleter!.isCompleted) {
      _safeCompleteError(_connectionCompleter!, 'Disconnected');
    }
    _connectionCompleter = null;

    try {
      await _channel?.sink.close();
    } catch (_) {}
    _channel = null;
    _isConnected = false;
  }

  void dispose() {
    disconnect();
    _controller?.close();
    _controller = null;
  }

  void _safeCompleteError(Completer completer, Object error) {
    if (!completer.isCompleted) completer.completeError(error);
  }

  void _safeComplete(Completer completer) {
    if (!completer.isCompleted) completer.complete();
  }

  // ---------------- Subscription Methods ----------------

  Future<void> subscribeToChats() async {
    await _waitForConnection();
    _sendSubscription('inbox-detail-added', GraphQLSubscriptions.inboxDetailAdded);
  }

  Future<void> subscribeToChatDetailAdded() async {
    await _waitForConnection();
    _sendSubscription('chat-detail-added', GraphQLSubscriptions.chatDetailAdded);
  }

  Future<void> subscribeToDeliveryStatus() async {
    await _waitForConnection();
    _sendSubscription('delivery-status', '''
      subscription DeliveryStatusChanged {
        deliverystatuschanged {
          inboxId
          deliverytimestamp
          messageId
        }
      }
    ''');
  }

  Future<void> subscribeToReceiptReadStatus() async {
    await _waitForConnection();
    _sendSubscription('receipt-read-status', '''
      subscription ReceiptReadStatusChanged {
        receiptreadstatuschanged {
          inboxId
          receiptreadtimestamp
        }
      }
    ''');
  }

  Future<void> subscribeToInboxDetailChanged() async {
    await _waitForConnection();
    _sendSubscription('inbox-detail-changed', GraphQLSubscriptions.inboxDetailChanged);
  }

  Future<void> _waitForConnection() async {
    if (!_isConnected) {
      if (_connectionCompleter != null && !_connectionCompleter!.isCompleted) {
        await _connectionCompleter!.future;
      } else {
        throw Exception('Not connected to WebSocket');
      }
    }
  }

  void _sendSubscription(String idPrefix, String query) {
    if (_channel == null) return;

    final subscribeMessage = {
      'type': 'subscribe', // graphql-transport-ws
      'id': idPrefix, // Use fixed ID to replace previous subscription on same connection if exists
      'payload': {
        'query': query,
        'variables': <String, dynamic>{},
      },
    };

    debugPrint('📤 [WS] Sending subscribe for: $idPrefix');
    _channel!.sink.add(jsonEncode(subscribeMessage));
  }
}