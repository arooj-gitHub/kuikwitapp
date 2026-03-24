
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../chat_details_screen.dart';


class ChatAppBar extends StatelessWidget {
  final String? customerName;
  final String? customerPicture;
  final String? pageName;
  final String? inboxId;
  final String? source;
  final String? customerId;
  final bool isSalesDone;
  final bool isSearchMode;
  final VoidCallback onBackTap;
  final VoidCallback onSearchTap;
  final VoidCallback onMoreTap;
  final VoidCallback? onAddTap;

  const ChatAppBar({
    super.key,
    this.customerName,
    this.customerPicture,
    this.pageName,
    this.inboxId,
    this.source,
    this.customerId,
    required this.isSalesDone,
    required this.isSearchMode,
    required this.onBackTap,
    required this.onSearchTap,
    required this.onMoreTap,
    this.onAddTap,
  });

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
      right: -2,
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 2,
              offset: const Offset(0, 1),
            )
          ]
        ),
        padding: const EdgeInsets.all(1.5),
        child: Image.asset(iconAsset, fit: BoxFit.contain),
      ),
    );
  }

  Widget _buildAvatar() {
    bool isInvalid = customerPicture == null || 
                     customerPicture!.isEmpty || 
                     customerPicture == 'assets/images/male.png' || 
                     customerPicture!.toLowerCase() == 'null';

    Widget initialsAvatar = CircleAvatar(
      radius: 20,
      backgroundColor: const Color(0xFF8B5CF6),
      child: Text(
        (customerName ?? 'U').trim().isNotEmpty 
            ? (customerName ?? 'U').trim().substring(0, (customerName ?? 'U').trim().length >= 2 ? 2 : 1).toUpperCase()
            : 'U',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    if (isInvalid) return initialsAvatar;

    if (!customerPicture!.startsWith('http')) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: const Color(0xFFE8E8E8),
        backgroundImage: AssetImage(customerPicture!),
      );
    }

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: customerPicture!,
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        placeholder: (context, url) => initialsAvatar,
        errorWidget: (context, url, error) => initialsAvatar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isTwilio = source?.toLowerCase() == 'twilio';
    bool isWhatsApp = source?.toLowerCase() == 'whatsapp';
    bool isPhoneChat = isTwilio || isWhatsApp;

    if (isPhoneChat) {
      return Container(
        padding: const EdgeInsets.only(top: 40, bottom: 20, left: 24, right: 24),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Row(
          children: [
            // Left side: Avatar with dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _buildAvatar(),
                  const SizedBox(width: 4),
                  const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey, size: 18),
                ],
              ),
            ),
            
            const Spacer(),
            
            // Center: Phone number and edit icon
            Row(
              children: [
                Text(
                  customerName ?? 'Unknown',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF8B5CF6)),
              ],
            ),
            
            const Spacer(),
            
            // Right side: + Add button
            GestureDetector(
              onTap: onAddTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFF6B21A8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 18),
                    SizedBox(width: 4),
                    Text(
                      'Add',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.only(top: 8, bottom: 8, left: 4, right: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBackTap,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            iconSize: 20,
            color: const Color(0xFF1F2937),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF8B5CF6).withOpacity(0.1),
                    width: 2,
                  ),
                ),
                child: _buildAvatar(),
              ),
              _getSourceIcon(source),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: () {
                if (inboxId != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatDetailsScreen(
                        inboxId: inboxId!,
                        customerName: customerName ?? 'Unknown',
                        customerPicture: customerPicture,
                        pageName: pageName,
                        customerId: customerId,
                      ),
                    ),
                  );
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      customerName ?? 'Unknown',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (pageName != null)
                      Text(
                        pageName!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B7280),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: onSearchTap,
                  icon: Icon(
                    isSearchMode ? Icons.close_rounded : Icons.search_rounded,
                    size: 20,
                  ),
                  color: const Color(0xFF4B5563),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: onMoreTap,
                  icon: const Icon(Icons.more_horiz_rounded, size: 20),
                  color: const Color(0xFF4B5563),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
