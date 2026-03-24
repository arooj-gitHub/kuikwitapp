import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/core/services/chat_subscription_service.dart';
import 'package:kuikwit/presentation/providers/social_auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/graphql/client.dart';
import 'firebase_options.dart';
import 'core/di/injection_container.dart' as di;
import 'core/services/notification_service.dart';
import 'core/utils/helper_functions.dart';
import 'core/utils/session_manager.dart';
import 'core/constants/app_constants.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'dart:convert';


import 'presentation/pages/onboarding/onboarding_screen.dart';
import 'presentation/pages/auth/sign_in_screen.dart';
import 'presentation/pages/dashboard/dashboard_screen.dart';
import 'presentation/pages/subscription/buy_package_screen.dart';

import 'presentation/providers/facebook_provider.dart';
import 'presentation/providers/instagram_provider.dart';
import 'presentation/providers/twilio_provider.dart';
import 'presentation/providers/users_provider.dart';
import 'presentation/providers/invite_provider.dart';
import 'presentation/providers/canned_responses_provider.dart';
import 'presentation/providers/labels_provider.dart';
import 'presentation/providers/dashboard_provider.dart';
import 'presentation/providers/report_provider.dart';
import 'presentation/providers/chat_subscription_provider.dart';
import 'presentation/providers/whatsapp_provider.dart';
import 'presentation/providers/subscription_provider.dart';
import 'presentation/providers/connectivity_provider.dart';
import 'presentation/widgets/connectivity_wrapper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await initHiveForFlutter(); // ✅ REQUIRED for graphql_flutter cache

  await di.init();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  // ✅ USE FACTORY HERE
  final GraphQLClient client = await GraphQLClientFactory.createClient();
  final subscriptionService = ChatSubscriptionService();
  await NotificationService().initialize();

  // Initialize Stripe here for app-wide billing
  Stripe.publishableKey = AppConstants.stripePubKey;

  final bool hasSeenOnboarding = await HelperFunctions.hasSeenOnboarding();
  final bool loggedIn = await HelperFunctions.checkLoginStatus();

  debugPrint('🔑 Login Status: $loggedIn');

  Widget initialScreen;
  if (!hasSeenOnboarding) {
    initialScreen = const OnboardingScreen();
  } else if (loggedIn) {
    bool hasIssue = false;
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      hasIssue = await HelperFunctions.hasSubscriptionIssue(userData);
      debugPrint('💳 Subscription Issue: $hasIssue for user ${userData['id']}');
    }
    
    if (hasIssue) {
      debugPrint('🚀 Redirecting to BuyPackageScreen');
      initialScreen = const BuyPackageScreen();
    } else {
      debugPrint('🚀 Redirecting to DashboardScreen');
      initialScreen = const DashboardScreen();
    }
  } else {
    initialScreen = const SignInScreen();
  }

  runApp(
    GraphQLProvider(
      client: ValueNotifier(client),
      child: MyApp(initialScreen: initialScreen,subscriptionService: subscriptionService,),
    ),
  );
}

class MyApp extends StatelessWidget {
  final Widget initialScreen;
  final ChatSubscriptionService subscriptionService;
  const MyApp({super.key, required this.initialScreen, required this.subscriptionService,});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<FacebookProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<InstagramProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<TwilioProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<UsersProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<CannedResponsesProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<LabelsProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<DashboardProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<ReportProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<WhatsAppProvider>()),

        // ✅ Pass GraphQL client to subscription provider
        ChangeNotifierProvider(
          create: (_) => ChatSubscriptionProvider(
              subscriptionService
          ),
        ),

        ChangeNotifierProvider(create: (_) => di.sl<SocialAuthProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<InviteProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<SubscriptionProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<ConnectivityProvider>()),
      ],
      child: MaterialApp(
        title: 'kuikwit',
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          fontFamily: 'Roboto',
          textTheme: GoogleFonts.robotoTextTheme(
            Theme.of(context).textTheme,
          ),
          useMaterial3: true,
        ),
        builder: (context, child) {
          return ConnectivityWrapper(child: child!);
        },
        home: initialScreen,
      ),
    );
  }
}