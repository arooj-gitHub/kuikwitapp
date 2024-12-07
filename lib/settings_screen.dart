
import 'package:flutter/material.dart';
import 'package:kuikwit/channel_screen.dart';
import 'package:kuikwit/get_canned_responses.dart';

import 'bottom_nav_bar.dart';
import 'custom_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFfff5f6f5),
        bottomNavigationBar: CustomBottomNavBar(selectedIndex: 3),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomAppBar(
              title: 'Settings',
              onBackPressed: () {
                Navigator.pop(context); // Go back to the previous screen
              },
            ),
            const SizedBox(height: 15,),
            Container(
                color: Colors.white,
                height: 350,
              child:SizedBox(

                child: ListView(children: [
                  ListTile(
                    title: const Text("Channels", style: TextStyle(
                        color:Color(0xff777777),
                        fontSize: 14,
                        fontWeight: FontWeight.w400),),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ChannelsScreen()),
                    ),
                  ),
                  const Divider( color:Color(0xffEFF2F6),thickness: 0.5,),
                  ListTile(
                    title: const Text("Chat widget", style: TextStyle(
                        color:Color(0xff777777),
                        fontSize: 14,
                        fontWeight: FontWeight.w400),),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {}, // Navigate to respective screen
                  ),
                  const Divider( color:Color(0xffEFF2F6),thickness: 0.5,),
                  ListTile(
                    title: const Text("Forms", style: TextStyle(
                        color:Color(0xff777777),
                        fontSize: 14,
                        fontWeight: FontWeight.w400),),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {}, // Navigate to respective screen
                  ),
                  const Divider( color:Color(0xffEFF2F6),thickness: 0.5,),
                  ListTile(
                    title: const Text("Canned responses", style: TextStyle(
                        color:Color(0xff777777),
                        fontSize: 14,
                        fontWeight: FontWeight.w400),),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const GetCannedResponses()),
                    ), // Navigate to respective screen
                  ),
                  const Divider( color:Color(0xffEFF2F6),thickness: 0.5,),
                  ListTile(
                    title: const Text("Labels", style: TextStyle(
                        color:Color(0xff777777),
                        fontSize: 14,
                        fontWeight: FontWeight.w400),),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {}, // Navigate to respective screen
                  ),
                  const Divider( color:Color(0xffEFF2F6),thickness: 0.5,),
                  ListTile(
                    title: const Text("Notifications", style: TextStyle(
                        color:Color(0xff777777),
                        fontSize: 14,
                        fontWeight: FontWeight.w400),),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {}, // Navigate to respective screen
                  ),
                ],),
              )
            ),

          ],
        ),
      ),
    );
  }
}