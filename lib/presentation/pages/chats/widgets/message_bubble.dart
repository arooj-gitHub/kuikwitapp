
import 'package:flutter/material.dart';
import 'package:kuikwit/data/models/chat_detail_model.dart';
import 'package:kuikwit/presentation/widgets/read_receipt_icon.dart';
import 'package:intl/intl.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final String? customerPicture;
  final String searchQuery;
  final Function(String) onImageTap;
  final Widget Function(String, String, bool)? buildMediaWidget;
  final VoidCallback? onReply;
  final ChatMessage? repliedMessage;

  const MessageBubble({
    super.key,
    required this.message,
    this.customerPicture,
    required this.searchQuery,
    required this.onImageTap,
     this.buildMediaWidget,
    this.onReply,
    this.repliedMessage, required bool isLastInGroup, required bool showAvatar,
  });

  bool get isOutgoing => message.messagetype == 'outgoing';

  bool get isSystem =>
      message.messagetype.startsWith('system_') ||
      (message.messagetext != null &&
          (message.messagetext!.toLowerCase() == 'sale done' ||
              message.messagetext!.toLowerCase() == 'sales done' ||
              message.messagetext!.toLowerCase() == 'chat closed' ||
              message.messagetext!.toLowerCase() == 'chat moved to done' ||
              message.messagetext!.toLowerCase() == 'marked as sales done'));

  bool get isFailed =>
      message.success != 'ok' &&
      message.success != 'sent' &&
      message.success != 'pending' &&
      message.success.isNotEmpty;

  String _formatTimestamp(String timestamp) {
    try {
      final date = DateTime.fromMillisecondsSinceEpoch(int.parse(timestamp));
      return DateFormat('hh:mm a').format(date);
    } catch (e) {
      return timestamp;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color:(message.mediatype=="audio" ||message.mediatype=="image" || message.mediatype=="thumb"   )?Colors.transparent: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (message.messagetext?.toLowerCase().contains('sale') ?? false)
                      const Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF10B981)),
                    if (message.messagetext?.toLowerCase().contains('moved') ?? false)
                      const Icon(Icons.swap_horiz_rounded, size: 14, color: Color(0xFF8B5CF6)),
                    if (message.messagetext?.toLowerCase().contains('sale') ?? false || message.messagetext!.toLowerCase().contains('moved') ?? false)
                      const SizedBox(width: 6),
                    Text(
                      message.messagetext ?? '',
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: isOutgoing ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isOutgoing ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isOutgoing) ...[
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: const Color(0xFFE5E7EB),
                    backgroundImage: customerPicture != null && customerPicture!.isNotEmpty
                        ? NetworkImage(customerPicture!)
                        : null,
                    child: customerPicture == null || customerPicture!.isEmpty
                        ? const Icon(Icons.person, size: 16, color: Colors.grey)
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
              ],

              if (onReply != null && isOutgoing)
                GestureDetector(
                  onTap: onReply,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 24, right: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.reply_rounded,
                      size: 16,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ),
              
              Flexible(
                child: Column(
                  crossAxisAlignment: isOutgoing ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: isOutgoing  && !(message.mediatype=="audio" ||message.mediatype=="image" || message.mediatype=="thumb"   )
                                ? const LinearGradient(
                                    colors: [Color(0xFF8B5CF6), Color(0xFF6B21A8)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isOutgoing ? null :(message.mediatype=="audio" ||message.mediatype=="image" || message.mediatype=="thumb"   )?Colors.transparent: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isOutgoing ? 16 : 4),
                              bottomRight: Radius.circular(isOutgoing ? 4 : 16),
                            ),
                            boxShadow:(message.mediatype=="audio" ||message.mediatype=="image" || message.mediatype=="thumb"   )?[]: [
                              BoxShadow(
                                color: isOutgoing
                                    ? const Color(0xFF8B5CF6).withOpacity(0.2)
                                    : Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (repliedMessage != null)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border(
                                      left: BorderSide(
                                        color: isOutgoing ? Colors.white30 : const Color(0xFF8B5CF6),
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        repliedMessage!.messagetype == 'outgoing' ? 'You' : 'Customer',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isOutgoing ? Colors.white70 : const Color(0xFF8B5CF6),
                                        ),
                                      ),
                                      Text(
                                        repliedMessage!.messagetext ?? 'Media',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isOutgoing ? Colors.white60 : Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              // Display media if present
                              if (message.mediatype != null &&
                                  message.file != null &&
                                  message.file!.isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: buildMediaWidget?.call(
                                    message.mediatype!,
                                    message.file!,
                                    isOutgoing,
                                  ),
                                ),
                                
                              // Display text message if present
                              if (message.messagetext != null &&
                                  message.messagetext!.isNotEmpty) ...[
                                if (message.mediatype != null &&
                                    message.file != null &&
                                    message.file!.isNotEmpty)
                                  const SizedBox(height: 10),
                                _buildHighlightedText(
                                  message.messagetext!,
                                  searchQuery,
                                  isOutgoing ? Colors.white : const Color(0xFF1F2937),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isOutgoing && isFailed)
                            const Icon(Icons.error_rounded, color: Colors.red, size: 12),
                          if (isOutgoing && isFailed) const SizedBox(width: 4),
                          
                          Text(
                            _formatTimestamp(message.messagetimestamp),
                            style: TextStyle(
                              color: isOutgoing ? Colors.white.withOpacity(0.6) : Colors.black45,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          
                          if (isOutgoing && !isFailed) ...[
                            const SizedBox(width: 4),
                            ReadReceiptIcon(
                              deliveryTimestamp: message.deliverytimestamp,
                              receiptReadTimestamp: message.receiptreadtimestamp,
                              size: 12,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (onReply != null && !isOutgoing)
                GestureDetector(
                  onTap: onReply,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 24, left: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.reply_rounded,
                      size: 16,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ),
              
              if (isOutgoing) ...[
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const CircleAvatar(
                    radius: 14,
                    backgroundColor: Color(0xFFE5E7EB),
                    child: Icon(Icons.person, size: 16, color: Colors.grey),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightedText(String text, String query, Color defaultColor) {
    if (query.isEmpty || !text.toLowerCase().contains(query)) {
      return Text(
        text,
        style: TextStyle(
          color: defaultColor,
          fontSize: 14,
          height: 1.4,
          fontWeight: FontWeight.w400,
        ),
      );
    }

    final String lowerText = text.toLowerCase();
    final List<TextSpan> spans = [];
    int start = 0;
    int index = lowerText.indexOf(query, start);

    while (index != -1) {
      if (index > start) {
        spans.add(TextSpan(
          text: text.substring(start, index),
          style: TextStyle(
            color: defaultColor,
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w400,
          ),
        ));
      }

      spans.add(TextSpan(
        text: text.substring(index, index + query.length),
        style: TextStyle(
          backgroundColor: const Color(0xFFFFD700).withOpacity(0.5),
          color: isOutgoing ? Colors.white : Colors.black,
          fontSize: 14,
          height: 1.4,
          fontWeight: FontWeight.bold,
        ),
      ));

      start = index + query.length;
      index = lowerText.indexOf(query, start);
    }

    if (start < text.length) {
      spans.add(TextSpan(
        text: text.substring(start),
        style: TextStyle(
          color: defaultColor,
          fontSize: 14,
          height: 1.4,
          fontWeight: FontWeight.w400,
        ),
      ));
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }
}
