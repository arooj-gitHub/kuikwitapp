import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/helper_functions.dart';
import '../../pages/chats/all_chats_screen.dart';
import '../../pages/dashboard/dashboard_screen.dart';
import '../../pages/settings/settings_screen.dart';
import '../../pages/users/users_screen.dart';



class CustomBottomNavBar extends StatefulWidget {
  int selectedIndex;
  CustomBottomNavBar({super.key, 
    required this.selectedIndex,
  });
  @override
  _CustomBottomNavBarState createState() => _CustomBottomNavBarState();
}
class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      if (mounted) {
        setState(() {
          final designation = userData['designation'];
          String? role;
          if (designation is Map) {
            role = designation['name']?.toString().toLowerCase();
          } else {
            role = designation?.toString().toLowerCase();
          }
          _userRole = role;
        });
      }
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      widget.selectedIndex = index;
    });
  }

  void _handleNavigation(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AllChatsScreen()),
        );
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const UsersScreen()),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(36), // More rounded, pill-like shape
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: widget.selectedIndex == 0 ? Icons.home : Icons.home_outlined,
                label: 'Home',
                index: 0,
                isSelected: widget.selectedIndex == 0,
              ),
              _buildNavItem(
                icon: Icons.chat_bubble_outline,
                label: 'Chats',
                index: 1,
                isSelected: widget.selectedIndex == 1,
              ),
              if (_userRole != null && _userRole != 'agent')
                _buildNavItem(
                  icon: Icons.people_outline,
                  label: 'Users',
                  index: 2,
                  isSelected: widget.selectedIndex == 2,
                ),
              _buildNavItem(
                icon: Icons.settings_outlined,
                label: 'Settings',
                index: 3,
                isSelected: widget.selectedIndex == 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isSelected,
  }) {
    // Calculate text width for underline
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    final textWidth = textPainter.size.width;

    return GestureDetector(
      onTap: () {
        _onItemTapped(index);
        _handleNavigation(index);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon with circular background for selected item
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Green dot/glow above the icon (for selected item)
               /* if (isSelected)
                  Positioned(
                    top: -6,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryGreen.withOpacity(0.6),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),*/
                // Icon container
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryPurple : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? Colors.white : AppColors.primaryPurple.withOpacity(0.6),
                    size: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
         /*   Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Green glow effect for selected item (behind underline)
                if (isSelected)
                  Positioned(
                    bottom: -4,
                    child: Container(
                      width: textWidth + 6,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryGreen.withOpacity(0.3),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                // Text label
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.primaryPurple
                        : AppColors.primaryPurple.withOpacity(0.6),
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                // Green underline for selected item
                if (isSelected)
                  Positioned(
                    bottom: -3,
                    child: Container(
                      width: textWidth + 4, // Extend slightly beyond text
                      height: 2.5,
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),*/
          ],
        ),
      ),
    );
  }
}
