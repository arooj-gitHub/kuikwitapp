
import 'package:flutter/material.dart';
import 'package:kuikwit/chats/transfer_chat.dart';
import 'package:kuikwit/chats/widgets/messages_more_filter_option.dart';

import 'widgets/messages_more_filter_option.dart';
import 'widgets/move_transfer_chat_dialog.dart';


class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({super.key});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFfff5f6f5),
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
                          width: 8),
                      const CircleAvatar(
                        backgroundImage: AssetImage('assets/images/male.png'),
                      ),
                      const SizedBox(
                          width: 8),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                             height : 8),
                           Text(
                            "Andrew Jones",
                            style: TextStyle(
                              color: Color(0xff272525),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                           Text(
                            "View details...",
                            style: TextStyle(
                              color: Color(0xff838383),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],),// Add spacing between the icon and title

                    ],
                  ),
                  Row(
                    children: [
                      Image.asset("assets/images/search.png",height: 24,width:24),
                      SizedBox(width:12),
                      GestureDetector(
                          onTap: () {
                            _showTransferMoveOptionBottomSheet(context);
                          },
                          child: const Icon(Icons.more_horiz,color:Color(0xff272525),size:22))
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(
              height: 15,
            ),
            Expanded(child:ListView.builder(
                itemCount:10,
                itemBuilder: (context,index){return Container(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Text("hello"));})),
            Row(children: [
              SizedBox(width:8),
              GestureDetector(
                onTap:(){
                  _showMoreOptionBottomSheet(context);
                },
                child: Container(
                  height:24,width:24,
                  decoration: BoxDecoration(
                    color:Color(0xff4D1277),
                   shape: BoxShape.circle,
                  ),
                  child:Center(child:Icon(Icons.add,color:Colors.white,size:16))
                ),
              ),
              SizedBox(width:8),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 16.0),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Type a message',

                      suffixIcon: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Image.asset("assets/images/emoji.png",height:20,width:20),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),
              SizedBox(width:8),
              Image.asset("assets/images/send.png",height:24,width:24),
              SizedBox(width:8),
            ],)

          ],
        ),
      ),
    );
  }

  void _showMoreOptionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return const FilterMessageByMoreOptions();
      },
    );
  }

  void _showTransferMoveOptionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return  MoveTransferChatDialog(
          onTapClosedChat: (){},
          onTapTransferChat:(){
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) =>  TransferChatScreen(  )),
            );
          } ,
        );
      },
    );
  }
}

