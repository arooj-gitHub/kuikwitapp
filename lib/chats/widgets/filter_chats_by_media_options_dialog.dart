import 'package:flutter/material.dart';

class FilterChatsByMediaOptionsDialog extends StatelessWidget {
  const FilterChatsByMediaOptionsDialog(
      {super.key,
      required this.onTapLabel,
      required this.onTapDone,
      required this.onTapInst,
      required this.onTapMessenger,
      required this.onTapUnread,
      required this.onTapWhatsapp});
  final Function() onTapLabel;
  final Function() onTapMessenger;
  final Function() onTapInst;
  final Function() onTapWhatsapp;
  final Function() onTapDone;
  final Function() onTapUnread;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          color: Colors.white),
      // padding: EdgeInsets.all(16),
      child: SingleChildScrollView(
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
                "Filter By",
                style: const TextStyle(
                    color: Color(0xff272525),
                    fontSize: 18,
                    fontWeight: FontWeight.w600),
              ),
            ),
            _buildListTile(
                'Messenger', '', "assets/images/mesGrey.png", onTapMessenger),
            const Divider(
              color: Color(0xffEFF2F6),
              thickness: 0.5,
            ),
            _buildListTile(
                'Instagram', '', "assets/images/inst.png", onTapInst),
            const Divider(
              color: Color(0xffEFF2F6),
              thickness: 0.5,
            ),
            _buildListTile(
                'WhatsApp', '', 'assets/images/whatsapp.png', onTapWhatsapp),
            const Divider(
              color: Color(0xffEFF2F6),
              thickness: 0.5,
            ),
            _buildListTile(
                'Unread', '', 'assets/images/message.png', onTapUnread),
            const Divider(
              color: Color(0xffEFF2F6),
              thickness: 0.5,
            ),
            _buildListTile('Labels', '', 'assets/images/label.png', onTapLabel),
            const Divider(
              color: Color(0xffEFF2F6),
              thickness: 0.5,
            ),
            _buildListTile('Follow up', '', 'assets/images/follow.png', () {}),
            const Divider(
              color: Color(0xffEFF2F6),
              thickness: 0.5,
            ),
            _buildListTile('Done', '', 'assets/images/done.png', onTapDone),
          ],
        ),
      ),
    );
  }

  ListTile _buildListTile(String title, String subtitle, String icon, onTap) {
    return ListTile(
      onTap: onTap,
      leading: Image.asset(icon, height: 24, width: 24),
      title: Text(
        title,
        style: const TextStyle(
            color: Color(0xff777777),
            fontSize: 14,
            fontWeight: FontWeight.w400),
      ),
      subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
    );
  }
}
