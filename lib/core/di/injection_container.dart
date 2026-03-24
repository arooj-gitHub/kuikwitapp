import 'dart:async';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:http/http.dart' as http;
import '../../data/repositories/twilio_repository_impl.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../data/repositories/report_repository_impl.dart';
import '../../presentation/providers/twilio_provider.dart';
import '../../presentation/providers/dashboard_provider.dart';
import '../../presentation/providers/chat_room_provider.dart';
import '../../presentation/providers/chat_subscription_provider.dart';
import '../../presentation/providers/report_provider.dart';
import '../../presentation/providers/whatsapp_provider.dart';
import '../../presentation/providers/invite_provider.dart';
import '../../presentation/providers/social_auth_provider.dart';
import '../services/chat_subscription_service.dart';
import '../../presentation/providers/connectivity_provider.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/repositories/invite_repository.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../data/repositories/user_invites_repository_impl.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../domain/repositories/chat_repository.dart';
import '../network/network_info.dart';
import '../../data/datasources/facebook_local_datasource.dart';
import '../../data/datasources/facebook_remote_datasource.dart';
import '../../data/datasources/instagram_local_datasource.dart';
import '../../data/datasources/instagram_remote_datasource.dart';
import '../../data/datasources/twilio_remote_datasource.dart';
import '../../data/datasources/dashboard_remote_datasource.dart';
import '../../data/datasources/report_remote_datasource.dart';
import '../../data/datasources/subscription_remote_datasource.dart';
import '../../data/datasources/users_remote_datasource.dart';
import '../../data/datasources/user_details_remote_datasource.dart';
import '../../data/datasources/canned_responses_remote_datasource.dart';
import '../../data/datasources/labels_remote_datasource.dart';
import '../../data/repositories/facebook_repository_impl.dart';
import '../../data/repositories/instagram_repository_impl.dart';
import '../../data/repositories/subscription_repository_impl.dart';
import '../../data/repositories/users_repository_impl.dart';
import '../../data/repositories/user_details_repository_impl.dart';
import '../../data/repositories/canned_responses_repository_impl.dart';
import '../../data/repositories/labels_repository_impl.dart';
import '../../domain/repositories/facebook_repository.dart';
import '../../domain/repositories/instagram_repository.dart';
import '../../domain/repositories/twilio_repository.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/repositories/report_repository.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../../domain/repositories/users_repository.dart';
import '../../domain/repositories/user_details_repository.dart';
import '../../domain/repositories/canned_responses_repository.dart';
import '../../domain/repositories/labels_repository.dart';
import '../../domain/usecases/facebook/authenticate_with_facebook.dart';
import '../../domain/usecases/facebook/connect_facebook_page.dart';
import '../../domain/usecases/facebook/get_facebook_pages.dart';
import '../../domain/usecases/instagram/authenticate_with_instagram.dart';
import '../../domain/usecases/instagram/connect_instagram_account.dart';
import '../../domain/usecases/instagram/get_instagram_accounts.dart';
import '../../domain/usecases/twilio/get_twilio_configuration.dart';
import '../../domain/usecases/twilio/add_twilio_configuration.dart';
import '../../domain/usecases/subscription/get_packages_details.dart';
import '../../domain/usecases/subscription/get_current_subscription.dart';
import '../../domain/usecases/subscription/add_payment_method.dart';
import '../../domain/usecases/subscription/remove_payment_method.dart';
import '../../domain/usecases/users/get_users.dart';
import '../../domain/usecases/user_details/get_specific_pages.dart';
import '../../domain/usecases/user_details/get_all_pages.dart';
import '../../domain/usecases/user_details/update_user.dart';
import '../../domain/usecases/canned_responses/get_canned_responses.dart';
import '../../domain/usecases/canned_responses/add_canned_response.dart';
import '../../domain/usecases/canned_responses/update_canned_response.dart';
import '../../domain/usecases/canned_responses/delete_canned_response.dart';
import '../../domain/usecases/labels/get_labels.dart';
import '../../domain/usecases/labels/add_label.dart';
import '../../domain/usecases/labels/update_label.dart';
import '../../domain/usecases/labels/remove_label.dart';
import '../../domain/usecases/dashboard/get_user_active_chat_count.dart';
import '../../domain/usecases/dashboard/get_user_sales_done_count.dart';
import '../../domain/usecases/dashboard/get_user_closed_chats.dart';
import '../../domain/usecases/dashboard/get_user_total_chat_count.dart';
import '../../domain/usecases/dashboard/get_dashboard_users.dart';
import '../../domain/usecases/dashboard/get_chat_count_per_page_per_day.dart';
import '../../domain/usecases/dashboard/get_user_pending_chats_data.dart';
import '../../domain/usecases/report/get_report_chat_tabular_data.dart';
import '../../domain/usecases/report/get_report_chat_counts_per_page_graphical_data.dart';
import '../../presentation/providers/facebook_provider.dart';
import '../../presentation/providers/instagram_provider.dart';
import '../../presentation/providers/subscription_provider.dart';
import '../../presentation/providers/users_provider.dart';
import '../../presentation/providers/user_details_provider.dart';
import '../../presentation/providers/canned_responses_provider.dart';
import '../../presentation/providers/labels_provider.dart';
import '../utils/helper_functions.dart';
import '../utils/session_manager.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Features - Facebook
  // Provider
  sl.registerFactory(
    () => FacebookProvider(

      facebookRepository: sl(),
      notificationRepository: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetFacebookPages(sl()));
  sl.registerLazySingleton(() => ConnectFacebookPage(sl()));
  sl.registerLazySingleton(() => AuthenticateWithFacebook(sl()));

  // Repository
  sl.registerLazySingleton<FacebookRepository>(
    () => FacebookRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<FacebookRemoteDataSource>(
    () => FacebookRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  sl.registerLazySingleton<FacebookLocalDataSource>(
    () => FacebookLocalDataSourceImpl(sharedPreferences: sl()),
  );

  // Features - Instagram
  // Provider
  sl.registerFactory(
    () => InstagramProvider(
      getInstagramAccounts: sl(),
      connectInstagramAccount: sl(),
      authenticateWithInstagram: sl(),
      instagramRepository: sl(),
      notificationRepository: sl(),
    ),
  );
  sl.registerFactory(
        () => WhatsAppProvider(dataSource: FacebookRemoteDataSourceImpl(
          clientFactory: _createGraphQLClient,
        ),

    ),
  );

  sl.registerLazySingleton(
    () => ChatSubscriptionProvider(sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetInstagramAccounts(sl()));
  sl.registerLazySingleton(() => ConnectInstagramAccount(sl()));
  sl.registerLazySingleton(() => AuthenticateWithInstagram(sl()));

  // Repository
  sl.registerLazySingleton<InstagramRepository>(
    () => InstagramRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<InstagramRemoteDataSource>(
    () => InstagramRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  sl.registerLazySingleton<InstagramLocalDataSource>(
    () => InstagramLocalDataSourceImpl(sharedPreferences: sl()),
  );

  // Features - Twilio
  // Provider
  sl.registerFactory(
    () => TwilioProvider(
      getTwilioConfiguration: sl(),
      addTwilioConfiguration: sl(),
      twilioRepository: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetTwilioConfiguration(sl()));
  sl.registerLazySingleton(() => AddTwilioConfiguration(sl()));

  // Repository
  sl.registerLazySingleton<TwilioRepository>(
    () => TwilioRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<TwilioRemoteDataSource>(
    () => TwilioRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  // Features - Subscription
  // Provider
  sl.registerFactory(
    () => SubscriptionProvider(
      getPackagesDetails: sl(),
      getCurrentSubscriptionUsecase: sl(),
      addPaymentMethodUsecase: sl(),
      removePaymentMethodUsecase: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetPackagesDetails(sl()));
  sl.registerLazySingleton(() => GetCurrentSubscription(sl()));
  sl.registerLazySingleton(() => AddPaymentMethod(sl()));
  sl.registerLazySingleton(() => RemovePaymentMethod(sl()));

  // Repository
  sl.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerFactory<SubscriptionRemoteDataSource>(
    () => SubscriptionRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  // Features - Users
  // Provider
  sl.registerFactory(
    () => UsersProvider(
      getUsers: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetUsers(sl()));

  // Repository
  sl.registerLazySingleton<UsersRepository>(
    () => UsersRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerFactory<UsersRemoteDataSource>(
    () => UsersRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  // Features - User Details
  // Provider
  sl.registerFactory(
    () => UserDetailsProvider(
      getSpecificPages: sl(),
      getAllPages: sl(),
      updateUser: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetSpecificPages(sl()));
  sl.registerLazySingleton(() => GetAllPages(sl()));
  sl.registerLazySingleton(() => UpdateUser(sl()));

  // Repository
  sl.registerLazySingleton<UserDetailsRepository>(
    () => UserDetailsRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerFactory<UserDetailsRemoteDataSource>(
    () => UserDetailsRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  // Features - Canned Responses
  // Provider
  sl.registerFactory(
    () => CannedResponsesProvider(
      getCannedResponses: sl(),
      addCannedResponse: sl(),
      updateCannedResponse: sl(),
      deleteCannedResponse: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetCannedResponses(sl()));
  sl.registerLazySingleton(() => AddCannedResponse(sl()));
  sl.registerLazySingleton(() => UpdateCannedResponse(sl()));
  sl.registerLazySingleton(() => DeleteCannedResponse(sl()));

  // Repository
  sl.registerLazySingleton<CannedResponsesRepository>(
    () => CannedResponsesRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerFactory<CannedResponsesRemoteDataSource>(
    () => CannedResponsesRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  // Features - Labels
  // Provider
  sl.registerFactory(
    () => LabelsProvider(
      getLabels: sl(),
      addLabel: sl(),
      updateLabel: sl(),
      removeLabel: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetLabels(sl()));
  sl.registerLazySingleton(() => AddLabel(sl()));
  sl.registerLazySingleton(() => UpdateLabel(sl()));
  sl.registerLazySingleton(() => RemoveLabel(sl()));

  // Repository
  sl.registerLazySingleton<LabelsRepository>(
    () => LabelsRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerFactory<LabelsRemoteDataSource>(
    () => LabelsRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  // Features - Dashboard
  // Provider
  sl.registerFactory(
    () => DashboardProvider(
      getUserActiveChatCount: sl(),
      getUserSalesDoneCount: sl(),
      getUserClosedChats: sl(),
      getUserTotalChatCount: sl(),
      getDashboardUsers: sl(),
      getChatCountPerPagePerDay: sl(),
      getUserPendingChatsData: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetUserActiveChatCount(sl()));
  sl.registerLazySingleton(() => GetUserSalesDoneCount(sl()));
  sl.registerLazySingleton(() => GetUserClosedChats(sl()));
  sl.registerLazySingleton(() => GetUserTotalChatCount(sl()));
  sl.registerLazySingleton(() => GetDashboardUsers(sl()));
  sl.registerLazySingleton(() => GetChatCountPerPagePerDay(sl()));
  sl.registerLazySingleton(() => GetUserPendingChatsData(sl()));

  // Repository
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  // Features - Report
  // Provider
  sl.registerFactory(
    () => ReportProvider(
      getReportChatTabularData: sl(),
      getReportChatCountsPerPageGraphicalData: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetReportChatTabularData(sl()));
  sl.registerLazySingleton(() => GetReportChatCountsPerPageGraphicalData(sl()));

  // Repository
  sl.registerLazySingleton<ReportRepository>(
    () => ReportRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<ReportRemoteDataSource>(
    () => ReportRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  // Core
  sl.registerLazySingleton<ChatSubscriptionService>(() => ChatSubscriptionService());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton<ConnectivityProvider>(() => ConnectivityProvider());

  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton<Connectivity>(() => Connectivity());

  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(_createGraphQLClient()),
  );

  sl.registerLazySingleton<InviteRepository>(
    () => InviteRepositoryImpl(_createGraphQLClient()),
  );

  sl.registerFactory(
    () => InviteProvider(
      inviteRepository: sl(),
      notificationRepository: sl(),
    ),
  );

  // Chat Feature
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );

  // Auth Feature
  sl.registerFactory(
    () => SocialAuthProvider(
      authRepository: sl(),
    ),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      clientFactory: _createGraphQLClient,
    ),
  );
}

GraphQLClient _createGraphQLClient() {
  return GraphQLClient(
    cache: GraphQLCache(),
    link: _createLink(),
  );
}

// Custom HTTP Client that adds cookies to requests
class CookieHttpClient extends http.BaseClient {
  final http.Client _inner;
  
  CookieHttpClient(this._inner);
  
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // Get tokens asynchronously
    final token = await HelperFunctions.getAccessToken();
    final refreshToken = await HelperFunctions.getRefreshToken();
    
    // Build cookie string matching web app format
    final List<String> cookies = [];
    if (token != null) {
      cookies.add('access-token=$token');
    }
    if (refreshToken != null) {
      cookies.add('refresh-token=$refreshToken');
    }
    
    // Add cookies to request headers
    if (cookies.isNotEmpty) {
      request.headers['Cookie'] = cookies.join('; ');
    }
    
    // Set a long timeout for media uploads (standard is often too short)
    return _inner.send(request).timeout(const Duration(minutes: 2));
  }
}

Link _createLink() {
  // Create custom HTTP client that adds cookies
  final httpClient = CookieHttpClient(http.Client());
  
  // Create HttpLink with static headers and custom HTTP client
  final httpLink = HttpLink(
    'https://salesc.greenmarketing.us:8081/graphql',
    httpClient: httpClient,
    defaultHeaders: {
      'Accept': 'application/json, application/graphql-response+json; charset=utf-8',
      'Accept-Language': 'en-US,en;q=0.9',
      'Origin': 'https://salesc.greenmarketing.us',
      'Referer': 'https://salesc.greenmarketing.us/',
    },
  );
  
  // AuthLink for Authorization header
  final authLink = AuthLink(
    getToken: () async {
      final token = await HelperFunctions.getAccessToken();
      return token != null ? 'Bearer $token' : null;
    },
  );

  final ErrorLink errorLink = ErrorLink(
    onGraphQLError: (request, forward, response) {
      if (response.errors != null) {
        for (var error in response.errors!) {
          if (error.message.toLowerCase().contains("session is expired")) {
            // Logout and redirect to login
            handleSessionExpired();
            break;
          }
        }
      }
      return forward(request);
    },
    onException: (request, forward, exception) {
      if (exception.toString().toLowerCase().contains("session is expired")) {
        handleSessionExpired();
      }
      return forward(request);
    },
  );
  
  // Chain: ErrorLink -> AuthLink -> HttpLink (with custom HTTP client for cookies)
  return errorLink.concat(authLink).concat(httpLink);
}
