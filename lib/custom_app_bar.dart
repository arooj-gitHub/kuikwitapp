

import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget {
  final String title;
  final VoidCallback onBackPressed;
  const CustomAppBar({super.key, required this.title,
    required this.onBackPressed,});

  @override
  Widget build(BuildContext context) {
    return  Container(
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
        children: [
          GestureDetector(
            child: const Icon(
              Icons.arrow_back,
              color: Color(0xff272525),
              size: 20,
            ),
            onTap: onBackPressed,
          ),
          const SizedBox(width: 8), // Add spacing between the icon and title
          Text(
            title,
            style: const TextStyle(
              color: Color(0xff272525),
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
