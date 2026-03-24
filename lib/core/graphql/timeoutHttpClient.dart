import 'package:http/http.dart' as http;

class TimeoutHttpClient extends http.BaseClient {
  final http.Client _inner;
  final Duration _timeout;

  TimeoutHttpClient(this._inner, {Duration timeout = const Duration(minutes: 10)})
      : _timeout = timeout;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    // Apply timeout to the underlying client's send() Future
    return _inner.send(request).timeout(_timeout);
  }

  @override
  void close() {
    _inner.close();
  }
}