

import 'package:flutter/material.dart';

class MoveTransferChatDialog extends StatelessWidget {
  const MoveTransferChatDialog({super.key,required this.onTapClosedChat,required this.onTapTransferChat});
  final Function() onTapTransferChat;
  final Function() onTapClosedChat;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          color: Colors.white),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 10,
          ),
          Container(
            width: 60,
            height: 4,
            color: Color(0xffD9D9D9),
          ),
          SizedBox(
            height: 10,
          ),
          Center(
            child: Text(
              "Option",
              style: const TextStyle(
                  color: Color(0xff272525),
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            ),
          ),
          _buildListTile('Transfer chat', '', "assets/images/Vector.png",onTapTransferChat),
          const Divider(
            color: Color(0xffEFF2F6),
            thickness: 0.5,
          ),
          _buildListTile('Move to done', '', "assets/images/done.png",onTapClosedChat),
        ],
      ),
    );
  }

  ListTile _buildListTile(String title, String subtitle, String icon,onTap) {
    return ListTile(
      onTap: onTap,
      leading: Image.asset(icon, width: 22,
        height: 22,),
      title: Text(title, style: const TextStyle(
          color: Color(0xff777777),
          fontSize: 14,
          fontWeight: FontWeight.w400),),
      subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
    );
  }

}
