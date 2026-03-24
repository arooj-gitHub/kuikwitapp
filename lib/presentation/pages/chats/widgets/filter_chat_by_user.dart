import 'package:flutter/material.dart';

class FilterChatByUser extends StatelessWidget {
  const FilterChatByUser({super.key});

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
              "Select",
              style: TextStyle(
                  color: Color(0xff272525),
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            ),
          ),
          _buildUserTile('My Chats', Colors.green),
          const Divider(
            color: Color(0xffEFF2F6),
            thickness: 0.5,
          ),
          _buildUserTile('Managers', Colors.orange),
          const Divider(
            color: Color(0xffEFF2F6),
            thickness: 0.5,
          ),
          _buildUserTile('Agents', Colors.orange),
        ],
      ),
    );
  }

  Widget _buildUserTile(String title, Color color) {
    return ListTile(
      trailing: Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
        ),
        child: Checkbox(
          value: false,
          onChanged: (bool? value) {},
          checkColor:const Color(0xffB7B7B7),
          shape: RoundedRectangleBorder(

            side:const BorderSide(color:Color(0xffB7B7B7)),
            borderRadius: BorderRadius.circular(12),
          ),
          activeColor: const Color(0xffB7B7B7),
          focusColor:const Color(0xffB7B7B7),
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
            color: Color(0xff777777),
            fontSize: 14,
            fontWeight: FontWeight.w400),
      ),
    );
  }
}
