import 'package:flutter/material.dart';

class UserChatData extends StatelessWidget {
  const UserChatData(
      {super.key,
      required this.userName,
      required this.image,
      required this.description,
      required this.unreadCount,
      required this.mediaIcon,
        required this.messTime,
        required this.status,
      required this.tags});
  final String userName;
  final String image;
  final String description;
  final String unreadCount;
  final List<String> tags;
  final String mediaIcon;
  final String messTime;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(

      child:   Row(
        children: [

          const SizedBox(
              width: 12),
           CircleAvatar(
            backgroundImage: AssetImage(image),
          ),
          SizedBox(width:8),
           Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                userName,
                style: TextStyle(
                  color: Color(0xff272525),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
               description,
                style: TextStyle(
                  color: Color(0xff838383),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],),// Add spacing between the icon and title

        ],
      ),
    );
  }
}
