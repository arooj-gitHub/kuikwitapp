import 'package:flutter/material.dart';
import 'package:kuikwit/chats/all_chats_screen.dart';
import 'package:kuikwit/home_screen.dart';
import 'package:kuikwit/more_settings.dart';
import 'package:kuikwit/profile_screen.dart';
import 'package:kuikwit/settings_screen.dart';

import 'ShowAllChatScreen.dart';

class CustomBottomNavBar extends StatefulWidget {
   int selectedIndex;
   CustomBottomNavBar({
    required this.selectedIndex
});
  @override
  _CustomBottomNavBarState createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {


  void _onItemTapped(int index) {
    setState(() {
      widget.selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: Colors.white,
      type: BottomNavigationBarType.fixed, // Keeps icons fixed even with more than 3 items
      items:  [
        BottomNavigationBarItem(
          icon: Padding(
            padding: const EdgeInsets.only(top:8.0),
            child: Image.asset("assets/images/chat.png",height: 24,width:24,color:widget.selectedIndex==0? const Color(0xFF4D1277): const Color(0xFF777777)),
          ),
          label: '',
        ),
        BottomNavigationBarItem(
          icon: Image.asset("assets/images/profile.png",height: 24,width:24,color:widget.selectedIndex==1? const Color(0xFF4D1277): const Color(0xFF777777)),
          label: '',
        ),
        BottomNavigationBarItem(
          icon:Image.asset("assets/images/home.png",height: 24,width:24,color:widget.selectedIndex==2? const Color(0xFF4D1277): const Color(0xFF777777)),
          label: '',
        ),
        BottomNavigationBarItem(
          icon: Image.asset("assets/images/setting.png",height: 24,width:24,color:widget.selectedIndex==3? const Color(0xFF4D1277): const Color(0xFF777777)),
          label: '',
        ),
        BottomNavigationBarItem(
          icon: Image.asset("assets/images/menu.png",height: 24,width:24,color:widget.selectedIndex==4? const Color(0xFF4D1277): const Color(0xFF777777)),
          label: '',
        ),
      ],
      currentIndex: widget.selectedIndex,
      selectedItemColor: const Color(0xFF4D1277), // Selected icon color
      unselectedItemColor: const Color(0xFF777777), // Unselected icon color
      onTap: (index){
        switch (index) {
          case 0:
            {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) =>  AllChatsScreen()),
              );

            }
            break;

          case 1:
            {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) =>  ProfileScreen()),
              );

            }
            break;
          case 2:
            {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) =>  DashboardScreen()),
              );
            }
            break;
          case 3:
            {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) =>  SettingsScreen()),
              );
            }
            break;
          case 4:
            {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) =>  MoreSettingsScreen()),
              );
            }
            break;
          default:
            {
              //statements;
            }
            break;
        }
      },
    );
  }
}
