import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/auth_screens/sign_in_screen.dart';
import 'package:kuikwit/bottom_nav_bar.dart';
import 'package:kuikwit/custom_app_bar.dart';
import 'package:kuikwit/helper_functions.dart';
import 'package:kuikwit/report_screen.dart';
import 'package:kuikwit/repositories/settings_repository.dart';
import 'package:kuikwit/settings_screen.dart';

class MoreSettingsScreen extends StatefulWidget {
  const MoreSettingsScreen({super.key});

  @override
  State<MoreSettingsScreen> createState() => _MoreSettingsScreenState();
}

class _MoreSettingsScreenState extends State<MoreSettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        bottomNavigationBar: CustomBottomNavBar(selectedIndex: 4),
        backgroundColor: const Color(0xFFfff5f6f5),
        body: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomAppBar(
                title: 'More',
                onBackPressed: () {
                  Navigator.pop(context); // Go back to the previous screen
                },
              ),
              SizedBox(
                height: 15,
              ),
              Container(
                  color: Colors.white,
                  height: 500,
                  child: ListView(
                    children: [
                      ListTile(
                        leading: Image.asset("assets/images/report.png",
                            width: 22, height: 22),
                        title: const Text(
                          'Reports',
                          style: TextStyle(
                              color: Color(0xff777777),
                              fontSize: 14,
                              fontWeight: FontWeight.w400),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ReportScreen()),
                          );
                        },
                      ),
                      const Divider(
                        color: Color(0xffEFF2F6),
                        thickness: 0.5,
                      ),
                      ListTile(
                        leading: Image.asset("assets/images/marketplace.png",
                            width: 22, height: 22),
                        title: const Text(
                          'Marketplace',
                          style: TextStyle(
                              color: Color(0xff777777),
                              fontSize: 14,
                              fontWeight: FontWeight.w400),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {},
                      ),
                      const Divider(
                        color: Color(0xffEFF2F6),
                        thickness: 0.5,
                      ),
                      ListTile(
                        leading: Image.asset("assets/images/settingss.png",
                            width: 22, height: 22),
                        title: const Text(
                          'Settings',
                          style: TextStyle(
                              color: Color(0xff777777),
                              fontSize: 14,
                              fontWeight: FontWeight.w400),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => SettingsScreen()),
                          );
                        },
                      ),
                      const Divider(
                        color: Color(0xffEFF2F6),
                        thickness: 0.5,
                      ),
                      ListTile(
                        leading: Image.asset("assets/images/upgrade.png",
                            width: 22, height: 22),
                        title: const Text(
                          'Upgrade',
                          style: TextStyle(
                              color: Color(0xff777777),
                              fontSize: 14,
                              fontWeight: FontWeight.w400),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {},
                      ),
                      const Divider(
                        color: Color(0xffEFF2F6),
                        thickness: 0.5,
                      ),
                      ListTile(
                        leading: Image.asset("assets/images/globe.png",
                            width: 22, height: 22),
                        title: const Text(
                          'Visit Kuikwit.com',
                          style: TextStyle(
                              color: Color(0xff777777),
                              fontSize: 14,
                              fontWeight: FontWeight.w400),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {},
                      ),
                      const Divider(
                        color: Color(0xffEFF2F6),
                        thickness: 0.5,
                      ),
                      ListTile(
                        leading: Image.asset("assets/images/about.png",
                            width: 22, height: 22),
                        title: const Text(
                          'Help',
                          style: TextStyle(
                              color: Color(0xff777777),
                              fontSize: 14,
                              fontWeight: FontWeight.w400),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {},
                      ),
                      const Divider(
                        color: Color(0xffEFF2F6),
                        thickness: 0.5,
                      ),
                      Mutation(
                        options: MutationOptions(
                          document: gql(r'''
      mutation {
        logout {
          success
          error
          __typename
        }
      }
    '''), // The actual mutation string
                          onCompleted: (dynamic resultData) {
                            // Properly handle the response
                            if (resultData != null) {
                              final logoutResponse = resultData['logout'];
                              if (logoutResponse != null) {
                                final success = logoutResponse['success'];
                                final error = logoutResponse['error'];
                                if (success == 1) {
                                  print("Logout successful");
                                  // Add logic here to redirect the user or clear session data
                                } else {
                                  print("Logout failed: $error");
                                }
                              } else {
                                print(
                                    "Unexpected response structure: $resultData");
                              }
                            } else {
                              print("Result data is null");
                            }
                          },
                          onError: (error) {
                            print("GraphQL or network error occurred");
                            if (error != null) {
                              print("GraphQL Errors: ${error.graphqlErrors}");
                              print("Link Exception: ${error.linkException}");
                            }
                          },
                        ),
                        builder:
                            (RunMutation runMutation, QueryResult? result) {
                          return ListTile(
                            leading: Image.asset("assets/images/logout.png",
                                width: 22, height: 22),
                            title: const Text(
                              'Logout',
                              style: TextStyle(
                                color: Color(0xffE34D59),
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            onTap: () async {
                              try {
                                runMutation({});
                              } catch (e) {
                                print("Error running mutation: $e");
                              }
                            },
                          );
                        },
                      )
                    ],
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

/// backgroundColor: Color(0xFFfff5f6f5),
