import 'package:flutter/material.dart';

class ChatEmptyView extends StatelessWidget {
  final String message;

  const ChatEmptyView({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Text(
          message,
          style: const TextStyle(
            color: Color(0xFF838383),
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
