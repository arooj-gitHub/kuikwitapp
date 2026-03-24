/// GraphQL configuration constants and URLs
class GraphQLConfig {
  // Base configuration
  static const String httpUrl = 'https://salesc.greenmarketing.us:8081/graphql';
  static const String wsScheme = 'wss';
  static const String wsHost = 'salesc.greenmarketing.us';
  static const int port = 8081;
  static const String subscriptionPath = 'subscriptions';

  // Default headers for HTTP requests
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json, application/graphql-response+json; charset=utf-8',
    'Accept-Language': 'en-US,en;q=0.9',
    'Origin': 'https://salesc.greenmarketing.us',
    'Referer': 'https://salesc.greenmarketing.us/',
  };

  /// Generate WebSocket URL with user parameters
  static String getWebSocketUrl() {
    return '$wsScheme://$wsHost:$port/$subscriptionPath';
  }
}
