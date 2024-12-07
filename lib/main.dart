import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/helper_functions.dart';
import 'package:kuikwit/home_screen.dart';

import 'auth_screens/sign_in_screen.dart';

bool isLoggedIn=false;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
   isLoggedIn = await HelperFunctions.checkLoginStatus();
  runApp(GraphQLProvider(
    client: ValueNotifier(client),
    child: MyApp(),
  )
  );
}

final HttpLink httpLink = HttpLink('https://salesc.greenmarketing.us:8081/graphql');

final GraphQLClient client = GraphQLClient(
  cache: GraphQLCache(),
  link: httpLink,
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(

          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        fontFamily: 'Poppins',
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,

        ),
        useMaterial3: true,
      ),
      home:isLoggedIn?DashboardScreen(): SignInScreen(),
    );
  }
}

