import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/custom_app_bar.dart';
import 'bottom_nav_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final String accessToken = "your_access_token_here";

  final String query = """
    query {
      me(accessToken: "your_access_token_here") {
        id
        username
        pseudonym
        name
        status
        designation {
          name
        }
        email
        picture
        message
      }
    }
  """;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        bottomNavigationBar: CustomBottomNavBar(selectedIndex: 1),
        backgroundColor: const Color(0xFFfff5f6f5),
        body: Query(
          options: QueryOptions(
            document: gql(query),
          ),
          builder: (QueryResult result, {VoidCallback? refetch, FetchMore? fetchMore}) {
            if (result.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (result.hasException) {
              return Center(child: Text(result.exception.toString()));
            }

            final userData = result.data?['me'];

            if (userData == null) {
              return const Center(child: Text('No user data found'));
            }

            return Column(
              children: [
                CustomAppBar(
                  title: 'Profile',
                  onBackPressed: () {
                    Navigator.pop(context); // Go back to the previous screen
                  },
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage(userData['picture'] ?? 'https://example.com/profile.jpg'),
                    ),
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage(userData['picture'] ?? 'https://example.com/profile.jpg'),
                    ),
                    GestureDetector(
                      onTap:(){},
                      child:Icon(Icons.edit,color:Color(0xff777777),size:16)
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(userData['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(userData['pseudonym'] ?? ''),
                const SizedBox(height: 10),
                Text(userData['designation']['name'] ?? '', style: const TextStyle(color: Colors.blue)),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 20),
                  child: ListTile(
                    title: const Text('Upgrade your plan'),
                    subtitle: const Text(
                        '05 Days left in your trial. Upgrade your plan now before your account is hold.'),
                    trailing: ElevatedButton(
                      child: const Text('Upgrade now'),
                      onPressed: () {},
                    ),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Accepting chats', style: TextStyle(
                      color: Color(0xff777777),
                      fontSize: 14,
                      fontWeight: FontWeight.w400),),
                  value: true,
                  onChanged: (bool value) {},
                ),
                SwitchListTile(
                  title: const Text('Dark mode', style: TextStyle(
                      color: Color(0xff777777),
                      fontSize: 14,
                      fontWeight: FontWeight.w400),),
                  value: false,
                  onChanged: (bool value) {},
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
