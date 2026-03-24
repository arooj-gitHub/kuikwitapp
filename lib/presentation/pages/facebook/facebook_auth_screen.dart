import 'dart:async';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';


class FacebookWebViewScreen extends StatefulWidget {
  final String authUrl;
  const FacebookWebViewScreen({super.key, required this.authUrl});

  @override
  State<FacebookWebViewScreen> createState() => _FacebookWebViewScreenState();
}

class _FacebookWebViewScreenState extends State<FacebookWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _didPop = false;
  Timer? _jsTimer;


  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent("Mozilla/5.0 (Linux; Android 13; SM-G991B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/116.0.0.0 Mobile Safari/537.36")
      ..addJavaScriptChannel(
        'TokenCapture',
        onMessageReceived: (JavaScriptMessage message) {
          debugPrint('📨 [FacebookAuth] JS Channel received: ${message.message}');
          _handleJSToken(message.message);
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url;
            debugPrint('🔗 [FacebookAuth] Nav → $url');

            if (_tryExtractToken(url)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },

          onPageStarted: (url) {
            debugPrint('📄 [FacebookAuth] Started → $url');
            _tryExtractToken(url);
            _injectTokenCaptureScript();
          },

          onPageFinished: (url) {
            debugPrint('✅ [FacebookAuth] Finished → $url');
            if (mounted) setState(() => _isLoading = false);
            _tryExtractToken(url);
            _injectTokenCaptureScript();
            _startJSPolling();
          },

          onWebResourceError: (error) =>
              debugPrint('⚠️ [FacebookAuth] Error: ${error.description}'),
        ),
      )
      ..loadRequest(Uri.parse(widget.authUrl));
  }

  @override
  void dispose() {
    _jsTimer?.cancel();
    super.dispose();
  }

  void _injectTokenCaptureScript() {
    if (_didPop) return;
    _controller.runJavaScript('''
      (function() {
        if (window.__tokenCaptureInjected) return;
        window.__tokenCaptureInjected = true;

        function checkAndSend() {
          try {
            var hash = window.location.hash || '';
            var href = window.location.href || '';
            var combined = hash + '|||' + href;
            var match = combined.match(/access_token=([^&#]+)/);
            if (match && match[1] && match[1].indexOf('EA') === 0) {
              TokenCapture.postMessage(match[1]);
            }
          } catch(e) {}
        }

        checkAndSend();

        window.addEventListener('hashchange', function() {
          checkAndSend();
        });

        var origReplace = history.replaceState;
        history.replaceState = function() {
          checkAndSend();
          return origReplace.apply(this, arguments);
        };

        var attempts = 0;
        var interval = setInterval(function() {
          attempts++;
          checkAndSend();
          if (attempts > 100) clearInterval(interval);
        }, 50);
      })();
    ''');
  }

  void _handleJSToken(String token) {
    if (_didPop || !mounted) return;
    if (token.startsWith('EA')) {
      _popWithToken(token);
    }
  }

  bool _tryExtractToken(String url) {
    if (_didPop) return false;
    if (!url.contains('access_token=')) return false;

    final match = RegExp(r'access_token=([^&#\s]+)').firstMatch(url);
    final token = match?.group(1);

    if (token != null && token.startsWith('EA')) {
      return _popWithToken(token);
    }
    return false;
  }

  bool _popWithToken(String token) {
    if (_didPop || !mounted) return false;
    _didPop = true;
    _jsTimer?.cancel();
    debugPrint('✅ [FacebookAuth] EA token → ${token.substring(0, 10)}...');
    Navigator.pop(context, token);
    return true;
  }

  void _startJSPolling() {
    _jsTimer?.cancel();
    int attempts = 0;
    _jsTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      attempts++;
      if (_didPop || !mounted || attempts > 50) {
        timer.cancel();
        return;
      }
      _pollTokenViaJS();
    });
  }

  Future<void> _pollTokenViaJS() async {
    if (_didPop || !mounted) return;
    try {
      final result = await _controller.runJavaScriptReturningResult(
        '''
        (function() {
          try {
            var hash = window.location.hash || '';
            var href = window.location.href || '';
            var match = (hash + href).match(/access_token=([^&#]+)/);
            if (match && match[1] && match[1].indexOf('EA') === 0) {
              return match[1];
            }
            return '';
          } catch(e) { return ''; }
        })()
        '''
      );
      final token = result.toString().replaceAll('"', '');
      if (token.isNotEmpty && token.startsWith('EA')) {
        _popWithToken(token);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            // Close button overlay
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.black54),
                onPressed: () => Navigator.pop(context, null),
              ),
            ),
            if (_isLoading)
              Container(
                color: Colors.white,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Color(0xFF1877F2)),
                      SizedBox(height: 16),
                      Text(
                        'Loading Facebook login...',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
