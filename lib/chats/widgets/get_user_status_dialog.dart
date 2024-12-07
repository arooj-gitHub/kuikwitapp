
import 'package:flutter/material.dart';

class GetUserStatusDialog extends StatelessWidget {
  const GetUserStatusDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          color: Colors.white),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 10,),
          Container(
            width:60,height:4,color:Color(0xffD9D9D9),
          ),
          SizedBox(height: 10,),
          Center(
            child: Text(
              "Status",
              style: const TextStyle(
                  color: Color(0xff272525),
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            ),
          ),
          _buildStatusTile('Available', Colors.green),
          const Divider(
            color: Color(0xffEFF2F6),
            thickness: 0.5,
          ),
          _buildStatusTile('Away', Colors.orange),
        ],
      ),
    );
  }
  Widget _buildStatusTile(String title, Color color) {
    return ListTile(
      leading: Icon(Icons.circle, color: color, size: 16),
      title: Text(title, style: const TextStyle(
          color: Color(0xff777777),
          fontSize: 14,
          fontWeight: FontWeight.w400),),
    );
  }
}
