import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../../data/models/chat_detail_model.dart';
import '../../../../presentation/widgets/read_receipt_icon.dart';
import 'audio_player_message_widget.dart';
import 'video_player_message_widget.dart';

class MessageBubbleWidget extends StatelessWidget {
  final ChatMessage message;
  final bool isOutgoing;
  final String searchQuery;
  final String? customerPicture;
  
  const MessageBubbleWidget({
    super.key,
    required this.message,
    required this.isOutgoing,
    required this.searchQuery,
    this.customerPicture,
  });

  String _formatTimestamp(String timestamp) {
    try {
      final date = DateTime.fromMillisecondsSinceEpoch(int.parse(timestamp));
      return DateFormat('hh:mm a').format(date);
    } catch (e) {
      return timestamp;
    }
  }

  Widget _buildHighlightedText(String text, String query, Color defaultColor) {
    if (query.isEmpty || !text.toLowerCase().contains(query)) {
      return Text(
        text,
        style: TextStyle(
          color: defaultColor,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      );
    }

    final parts = text.split(RegExp('($query)', caseSensitive: false));
    return RichText(
      text: TextSpan(
        children: parts.map((part) {
          final isMatch = part.toLowerCase() == query.toLowerCase();
          return TextSpan(
            text: part,
            style: TextStyle(
              color: isMatch ? Colors.yellow : defaultColor,
              fontSize: 14,
              fontWeight: isMatch ? FontWeight.w600 : FontWeight.w400,
              backgroundColor: isMatch ? Colors.yellow.withOpacity(0.3) : Colors.transparent,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMediaWidget(BuildContext context, String mediatype, String fileUrl, bool isOutgoing) {
    if (fileUrl.isEmpty) {
      return Container(
        width: 250,
        height: 200,
        color: Colors.grey[300],
        child: const Icon(Icons.broken_image),
      );
    }

    if (mediatype.toLowerCase() == 'image') {
      return GestureDetector(
        onTap: () {
          _showImageFullScreen(context, fileUrl);
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: fileUrl,
            width: 150,
            height: 150,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              width: 150,
              height: 150,
              color: Colors.grey[300],
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              width: 150,
              height: 150,
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image),
            ),
          ),
        ),
      );
    } else if (mediatype.toLowerCase() == 'video') {
      return VideoPlayerMessageWidget(videoUrl: fileUrl);
    } else if (mediatype.toLowerCase() == 'audio') {
      return AudioPlayerMessageWidget(audioUrl: fileUrl, isOutgoing: isOutgoing);
    }
    return const SizedBox.shrink();
  }

  void _showImageFullScreen(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                    errorWidget: (context, url, error) => const Center(
                      child: Icon(Icons.broken_image, color: Colors.white, size: 64),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 40,
                right: 20,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final messageText = message.messagetext ?? '';
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isOutgoing 
            ? MainAxisAlignment.end 
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isOutgoing) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFFE8E8E8),
              backgroundImage: customerPicture != null && customerPicture!.isNotEmpty
                  ? NetworkImage(customerPicture!)
                  : const AssetImage('assets/images/male.png') as ImageProvider,
              onBackgroundImageError: (_, __) {},
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isOutgoing 
                    ? const Color(0xFF4D1277) 
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: isOutgoing 
                    ? null 
                    : Border.all(color: const Color(0xFFE8E8E8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Display media if present
                  if (message.mediatype != null && message.file != null && message.file!.isNotEmpty)
                    _buildMediaWidget(
                      context,
                      message.mediatype!,
                      message.file!,
                      isOutgoing,
                    ),
                  // Display text message if present
                  if (messageText.isNotEmpty) ...[
                    if (message.mediatype != null && message.file != null && message.file!.isNotEmpty)
                      const SizedBox(height: 8),
                    _buildHighlightedText(
                      messageText,
                      searchQuery,
                      isOutgoing ? Colors.white : const Color(0xFF272525),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTimestamp(message.messagetimestamp),
                        style: TextStyle(
                          color: isOutgoing 
                              ? Colors.white70 
                              : const Color(0xFF838383),
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (isOutgoing) ...[
                        const SizedBox(width: 4),
                        ReadReceiptIcon(
                          deliveryTimestamp: message.deliverytimestamp,
                          receiptReadTimestamp: message.receiptreadtimestamp,
                          size: 14,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isOutgoing) ...[
            const SizedBox(width: 8),
            // Placeholder for avatar on right side if needed, or just space
             const CircleAvatar(
               radius: 16,
               backgroundColor: Colors.transparent, // Invisible avatar for symmetry if desired, or remove
             ),
          ],
        ],
      ),
    );
  }
}
