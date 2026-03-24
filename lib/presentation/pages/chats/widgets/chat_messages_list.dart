import 'package:flutter/material.dart';
import '../../../../data/models/chat_detail_model.dart';
import 'message_bubble_widget.dart';
import 'chat_error_view.dart';
import 'chat_empty_view.dart';

class ChatMessagesList extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final List<ChatMessage> messages;
  final List<ChatMessage> filteredMessages;
  final bool isSearchMode;
  final String searchQuery;
  final String? customerPicture;
  final VoidCallback onRetry;

  const ChatMessagesList({
    super.key,
    required this.isLoading,
    this.error,
    required this.messages,
    required this.filteredMessages,
    required this.isSearchMode,
    required this.searchQuery,
    this.customerPicture,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && messages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    } else if (error != null && messages.isEmpty) {
      return ChatErrorView(error: error!, onRetry: onRetry);
    } else if (filteredMessages.isEmpty) {
      return ChatEmptyView(
        message: isSearchMode && searchQuery.isNotEmpty
            ? 'No messages found'
            : 'No messages yet',
      );
    } else {
      return ListView.builder(
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: filteredMessages.length,
        itemBuilder: (context, index) {
          final message = filteredMessages[index];
          final isOutgoing = message.messagetype == 'outgoing';
          
          return MessageBubbleWidget(
            message: message,
            isOutgoing: isOutgoing,
            searchQuery: searchQuery,
            customerPicture: customerPicture,
          );
        },
      );
    }
  }
}
