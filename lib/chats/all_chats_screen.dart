import 'package:flutter/material.dart';
import 'package:kuikwit/bottom_nav_bar.dart';
import 'package:kuikwit/chats/add_chat_label_screen.dart';
import 'package:kuikwit/chats/chat_room.dart';
import 'package:kuikwit/chats/widgets/filter_chats_by_media_options_dialog.dart';
import 'package:kuikwit/chats/widgets/get_user_status_dialog.dart';

import 'widgets/filter_chat_by_user.dart';
import 'widgets/user_chat_data.dart';

class AllChatsScreen extends StatefulWidget {
  const AllChatsScreen({super.key});

  @override
  State<AllChatsScreen> createState() => _AllChatsScreenState();
}

class _AllChatsScreenState extends State<AllChatsScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFfff5f6f5),
        bottomNavigationBar: CustomBottomNavBar(selectedIndex: 0),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              height: 56, // Standard app bar height
              decoration: const BoxDecoration(
                color: Colors.white, // Background color
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12, // Subtle shadow for separation
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        child: const Icon(
                          Icons.arrow_back,
                          color: Color(0xff272525),
                          size: 20,
                        ),
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                      const SizedBox(
                          width: 8), // Add spacing between the icon and title
                      const Text(
                        "Chats",
                        style: TextStyle(
                          color: Color(0xff272525),
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width:5),
                      GestureDetector(
                          onTap:(){
                            _showUserBottomSheet(context);
                          },
                          child: const Icon(Icons.keyboard_arrow_down,color:Color(0xff272525),size:20))
                    ],
                  ),

                  Row(
                    children: [
                      GestureDetector(
                          onTap: () {
                            _showfilterBottomSheet(context);
                          },
                          child: Image.asset("assets/images/filter.png",height:22,width:22)),
                      const SizedBox(width:12),
                      Image.asset("assets/images/search.png",height:22,width:22),
                      const SizedBox(width:12),
                      GestureDetector(
                          onTap: () {
                            _showStatusBottomSheet(context);
                          },
                          child: Image.asset("assets/images/timer.png",height:22,width:22))
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(
              height: 15,
            ),
            Expanded(
              child: Container(
                color:Colors.white,
                padding: EdgeInsets.symmetric(vertical:20),
                child: ListView.builder(
                    itemCount: 10,
                    itemBuilder: (context, index) {
                      return  Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap:(){
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) =>  ChatRoomScreen(  )),
                              );
                            },
                            child: UserChatData(
                              userName:"Roger Martinez",
                              image:"assets/images/male.png",
                              mediaIcon:"assets/images/set.png",
                              description:"You: Eusmoad sceer que molls cra.",
                              unreadCount:"2",
                              messTime: "04:08 AM",
                              status: "Closed",
                              tags:['abc','123'],
                            ),
                          ),
                          const Divider(
                            color: Color(0xffDFE2E5),
                            thickness: 0.8,
                          ),
                          SizedBox(height:16)

                        ],
                      );
                    }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStatusBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return const GetUserStatusDialog();
      },
    );
  }

  void _showfilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return  FilterChatsByMediaOptionsDialog(
          onTapMessenger: (){},
          onTapInst: (){},
          onTapWhatsapp: (){},
          onTapLabel: (){
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) =>  ChatLabelScreen(  )),
            );
          },
          onTapUnread: (){},
          onTapDone: (){},
        );
      },
    );
  }
  void _showUserBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return const FilterChatByUser();
      },
    );
  }
}
