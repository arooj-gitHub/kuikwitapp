import 'package:http/http.dart' as http;
import '../utils/helper_functions.dart';

/// Custom HTTP Client that automatically adds cookies to requests
class CookieHttpClient extends http.BaseClient {
  final http.Client _inner;

  CookieHttpClient(this._inner);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    await _addCookiesToRequest(request);
    return _inner.send(request);
  }

  /// Add authentication cookies to the request
  Future<void> _addCookiesToRequest(http.BaseRequest request) async {
    final cookies = await _buildCookieString();
    if (cookies.isNotEmpty) {
      request.headers['Cookie'] = cookies;
    }
  }

  /// Build cookie string from stored tokens
  Future<String> _buildCookieString() async {
    final List<String> cookies = [];

    final token = await HelperFunctions.getAccessToken();
    final refreshToken = await HelperFunctions.getRefreshToken();

    if (token != null) {
      cookies.add('access-token=$token');
    }

    if (refreshToken != null) {
      cookies.add('refresh-token=$refreshToken');
    }

    return cookies.join('; ');
  }
}
