import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import '../../core/network/network_info.dart';

class ConnectivityProvider with ChangeNotifier {
  final NetworkInfo networkInfo = GetIt.I<NetworkInfo>();
  
  bool _isConnected = true;
  bool get isConnected => _isConnected;

  StreamSubscription? _subscription;
  
  // List of callbacks to trigger when connection is restored
  final Set<AsyncCallback> _onReconnectCallbacks = {};

  ConnectivityProvider() {
    _initConnectivity();
  }

  Future<void> _initConnectivity() async {
    _isConnected = await networkInfo.isConnected;
    notifyListeners();

    _subscription = networkInfo.onConnectivityChanged.listen((results) {
      final newStatus = !results.contains(ConnectivityResult.none);
      
      if (newStatus && !_isConnected) {
        // Reconnected!
        _isConnected = true;
        _triggerReconnectCallbacks();
        notifyListeners();
      } else if (!newStatus && _isConnected) {
        // Lost connection
        _isConnected = false;
        notifyListeners();
      }
    });
  }

  void registerReconnectCallback(AsyncCallback callback) {
    _onReconnectCallbacks.add(callback);
  }

  void unregisterReconnectCallback(AsyncCallback callback) {
    _onReconnectCallbacks.remove(callback);
  }

  Future<void> _triggerReconnectCallbacks() async {
    for (final callback in _onReconnectCallbacks) {
      try {
        await callback();
      } catch (e) {
        debugPrint('Error triggering reconnect callback: \$e');
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
  
  // Manual trigger for testing or forced refresh
  Future<void> checkConnectivity() async {
    final status = await networkInfo.isConnected;
    if (status != _isConnected) {
      _isConnected = status;
      if (_isConnected) {
        _triggerReconnectCallbacks();
      }
      notifyListeners();
    }
  }
}
