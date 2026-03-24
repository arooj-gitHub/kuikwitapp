import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/constants/app_colors.dart';

class UserChatData extends StatelessWidget {
  const UserChatData({
    super.key,
    required this.userName,
    required this.image,
    required this.description,
    required this.unreadCount,
    required this.mediaIcon,
    required this.messTime,
    required this.status,
    required this.tags,
    this.source,
    this.isRead,
    this.isSalesDone,
  });

  final String userName;
  final String image;
  final String description;
  final String unreadCount;
  final List<String> tags;
  final String mediaIcon;
  final String messTime;
  final String status;
  final String? source;
  final bool? isRead;
  final bool? isSalesDone;

  Widget _getSourceIcon(String? source) {
    if (source == null) return const SizedBox.shrink();

    String iconAsset;

    switch (source.toLowerCase()) {
      case 'facebook':
        iconAsset = 'assets/images/Messenger.png';
        break;
      case 'instagram':
        iconAsset = 'assets/images/inst.png';
        break;
      case 'whatsapp':
        iconAsset = 'assets/images/whatsapp.png';
        break;
      case 'twilio':
        iconAsset = 'assets/images/Twilio.png';
        break;
      default:
        return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 0,
      right: 0,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ]
        ),
        padding: const EdgeInsets.all(2),
        child: Image.asset(iconAsset, fit: BoxFit.contain),
      ),
    );
  }

  Widget _buildAvatar() {
    bool isInvalid = image.isEmpty || image == 'assets/images/male.png' || image.toLowerCase() == 'null';

    Widget initialsAvatar = CircleAvatar(
      radius: 20,
      backgroundColor: const Color(0xFF8B5CF6), // Primary purple
      child: Text(
        userName.trim().isNotEmpty
            ? userName.trim().substring(0, userName.trim().length >= 2 ? 2 : 1).toUpperCase()
            : 'U',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    if (isInvalid) return initialsAvatar;

    if (!image.startsWith('http')) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: const Color(0xFFE8E8E8),
        backgroundImage: AssetImage(image),
      );
    }

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: image,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        placeholder: (context, url) => initialsAvatar,
        errorWidget: (context, url, error) => initialsAvatar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUnread = isRead == false || (unreadCount != '0' && unreadCount.isNotEmpty);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: isUnread ? AppColors.borderLight.withOpacity(0.5) : Colors.white,
       // borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.transparent, width: 1),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Profile picture with source
          Stack(
            clipBehavior: Clip.none,
            children: [
              _buildAvatar(),
              _getSourceIcon(source),
            ],
          ),
          const SizedBox(width: 16),
          // Name and message
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [ const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        userName,
                        style: const TextStyle(
                          color: Color(0xFF1F2937),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      messTime,
                      style: const TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        description,
                        style: TextStyle(
                          color: const Color(0xFF6B7280),
                          fontSize: 12,
                          fontWeight: isUnread ? FontWeight.w500 : FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                // Labels/Tags
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: tags.take(4).map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getLabelColor(tag).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          tag.trim(),
                          style: TextStyle(
                            color: _getLabelTextColor(tag),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getLabelColor(String tag) {
    final lowerTag = tag.toLowerCase();
    // Light green for "New customer" and similar
    if (lowerTag.contains('new') || lowerTag.contains('customer')) {
      return const Color(0xFFE8F5E9); // Light green
    }
    // Light blue for "Spectrum" and similar
    if (lowerTag.contains('spectrum') || lowerTag.contains('important')) {
      return const Color(0xFFE3F2FD); // Light blue
    }
    // Light orange/yellow for others
    if (lowerTag.contains('drop') || lowerTag.contains('onc')) {
      return const Color(0xFFFFF3E0); // Light orange
    }
    // Default light purple/grey
    return const Color(0xFFF3E5F5); // Light purple
  }

  Color _getLabelTextColor(String tag) {
    final lowerTag = tag.toLowerCase();
    // Dark green for "New customer"
    if (lowerTag.contains('new') || lowerTag.contains('customer')) {
      return const Color(0xFF2E7D32); // Dark green
    }
    // Dark blue for "Spectrum" and "Important"
    if (lowerTag.contains('spectrum') || lowerTag.contains('important')) {
      return const Color(0xFF1976D2); // Dark blue
    }
    // Dark orange for others
    if (lowerTag.contains('drop') || lowerTag.contains('onc')) {
      return const Color(0xFFE65100); // Dark orange
    }
    // Default dark purple
    return const Color(0xFF7B1FA2); // Dark purple
  }
}
