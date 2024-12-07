import 'package:flutter/material.dart';

class FilterMessageByMoreOptions extends StatelessWidget {
  const FilterMessageByMoreOptions({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildListTile(
              'Media', 'Share photos and videos', "assets/images/media.png"),
          _buildListTile(
              'Canned Response', 'Quickly insert this reply', "assets/images/media.png"),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset("assets/images/lock.png",height:24,width:24),
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [],)
                ],
              ),
              Switch(value: true, onChanged: (value) {}),
            ],
          ),
        ],
      ),
    );
  }

  ListTile _buildListTile(String title, String subtitle, String icon) {
    return ListTile(
      leading: Image.asset(icon,height:24,width:24),
      title: Text(
        title,
        style: const TextStyle(
            color: Color(0xff777777),
            fontSize: 14,
            fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle.isNotEmpty
          ? Text(
              subtitle,
              style: const TextStyle(
                  color: Color(0xff777777),
                  fontSize: 12,
                  fontWeight: FontWeight.w400),
            )
          : null,
    );
  }
}
