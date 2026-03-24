import 'package:flutter/material.dart';

class ChatInputAreaWidget extends StatelessWidget {
  final TextEditingController controller;
  final bool isSending;
  final bool hasSelectedMedia;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final VoidCallback onEmojiTap;

  const ChatInputAreaWidget({
    super.key,
    required this.controller,
    required this.isSending,
    required this.hasSelectedMedia,
    required this.onSend,
    required this.onAttach,
    required this.onEmojiTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: onAttach,
            child: Container(
              height: 24,
              width: 24,
              decoration: const BoxDecoration(
                color: Color(0xff4D1277),
                shape: BoxShape.circle,
              ),
              child: const Center(
                  child: Icon(Icons.add, color: Colors.white, size: 16)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 16.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: controller,
                onSubmitted: (_) {
                  onSend();
                },
                decoration: InputDecoration(
                  hintText: hasSelectedMedia
                      ? 'Add a caption (optional)...'
                      : 'Type a message...',
                  suffixIcon: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                        onTap: onEmojiTap,
                        child: Image.asset("assets/images/emoji.png",
                            height: 20, width: 20)),
                  ),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: isSending ? null : onSend,
            child: isSending
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Color(0xFF4D1277)),
                    ),
                  )
                : Image.asset("assets/images/send.png", height: 24, width: 24),
          ),
        ],
      ),
    );
  }
}
