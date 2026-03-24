import 'package:gql_websocket_link/gql_websocket_link.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:kuikwit/core/graphql/timeoutHttpClient.dart';
import '../utils/helper_functions.dart';
import 'config.dart';
import 'cookieClient.dart';

class GraphQLClientFactory {

  static Future<GraphQLClient> createClient() async {
    final link = await _createLink();

    return GraphQLClient(
      cache: GraphQLCache(store: InMemoryStore()),
      link: link,
    );
  }

  static Future<Link> _createLink() async {
    final httpLink = await _createHttpLink();
    final wsLink = await _createWebSocketLink();

    return Link.split(
          (request) => request.isSubscription,
      wsLink,      // Subscriptions → WebSocket
      httpLink,    // Queries/Mutations → HTTP
    );
  }

  static Future<Link> _createHttpLink() async {
    // Base client with cookies
    final baseClient = http.Client();
    final cookieClient = CookieHttpClient(baseClient);



    // ✅ Wrap with timeout so long uploads don't fail after 5s
    final httpClient = TimeoutHttpClient(
      cookieClient,
      timeout: const Duration(seconds: 60), // or higher if needed
    );

    final httpLink = HttpLink(
      GraphQLConfig.httpUrl,
      httpClient: httpClient,
      defaultHeaders: GraphQLConfig.defaultHeaders,
    );

    final authLink = AuthLink(
      getToken: () async {
        final token = await HelperFunctions.getAccessToken();
        return token != null ? 'Bearer $token' : null;
      },
    );

    return authLink.concat(httpLink);
  }

  static Future<Link> _createWebSocketLink() async {
    final token = await HelperFunctions.getAccessToken();
    final wsUrl = GraphQLConfig.getWebSocketUrl(); // e.g., wss://.../subscriptions

    print("Connecting WS (transport-ws): $wsUrl");

    final wsClientOptions = TransportWsClientOptions(
      socketMaker: WebSocketMaker.url(() => wsUrl),
      // async connection params (equivalent to initialPayload)
      connectionParams: () async {
        return {
          'Authorization': token != null ? 'Bearer $token' : '',
        };
      },
      lazy: false, // connect immediately
      keepAlive: const Duration(minutes: 30),
      retryAttempts: 999, // unlimited or set your preferred number
      retryWait: (attempt) => Future.delayed(const Duration(seconds: 10)),
      onNonLazyError: (error) => print('WebSocket error: $error'),
    );

    return TransportWebSocketLink(wsClientOptions);
  }
}
