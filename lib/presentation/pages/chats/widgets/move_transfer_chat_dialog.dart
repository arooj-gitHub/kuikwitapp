

import 'package:flutter/material.dart';

class MoveTransferChatDialog extends StatelessWidget {
  const MoveTransferChatDialog({
    super.key,
    required this.onTapClosedChat,
    required this.onTapTransferChat,
    this.onTapSalesDone,
    this.isSalesDone = false,
  });
  final Function() onTapTransferChat;
  final Function() onTapClosedChat;
  final Function()? onTapSalesDone;
  final bool isSalesDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          color: Colors.white),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 10,
          ),
          Container(
            width: 60,
            height: 4,
            color: const Color(0xffD9D9D9),
          ),
          const SizedBox(
            height: 10,
          ),
          const Center(
            child: Text(
              "Option",
              style: TextStyle(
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
            const Divider(
              color: Color(0xffEFF2F6),
              thickness: 0.5,
            ),
            _buildListTile(
              'Mark as Sales Done', 
            isSalesDone ? 'Already marked' : '', 
              Icons.check_circle_outline, 
            isSalesDone ? () {} : (onTapSalesDone ?? () {}),
            isEnabled: !isSalesDone,
            ),
        ],
      ),
    );
  }

  ListTile _buildListTile(String title, String subtitle, dynamic icon, onTap, {bool isEnabled = true}) {
    return ListTile(
      onTap: isEnabled ? onTap : null,
      enabled: isEnabled,
      leading: icon is String
          ? Image.asset(icon, width: 22, height: 22, color: isEnabled ? null : Colors.grey)
          : Icon(icon as IconData, size: 22, color: isEnabled ? const Color(0xFF4D1277) : Colors.grey),
      title: Text(title, style: TextStyle(
          color: isEnabled ? const Color(0xff777777) : Colors.grey,
          fontSize: 14,
          fontWeight: FontWeight.w400),),
      subtitle: subtitle.isNotEmpty ? Text(subtitle, style: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
          fontWeight: FontWeight.w400)) : null,
    );
  }

}
