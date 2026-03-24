import 'package:flutter/material.dart';

class FilterChatsByMediaOptionsDialog extends StatelessWidget {
  const FilterChatsByMediaOptionsDialog({
    super.key,
    required this.onTapLabel,
    required this.onTapDone,
    required this.onTapInst,
    required this.onTapMessenger,
    required this.onTapUnread,
    required this.onTapWhatsapp,
    required this.onTapAll,
    required this.onTapActive,
  });

  final Function() onTapLabel;
  final Function() onTapMessenger;
  final Function() onTapInst;
  final Function() onTapWhatsapp;
  final Function() onTapDone;
  final Function() onTapUnread;
  final Function() onTapAll;
  final Function() onTapActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE0E0E0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Filter by Platform',
                  style: TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _buildTile(
            context,
            title: 'All Platforms',
            subtitle: 'Show chats from all sources',
            asset: 'assets/images/message.png',
            onTap: onTapAll,
            tileColor: const Color(0xFFF3F4F6),
          ),
          _buildTile(
            context,
            title: 'Messenger',
            subtitle: 'Facebook Messenger chats',
            asset: 'assets/images/mesGrey.png',
            onTap: onTapMessenger,
            tileColor: const Color(0xFFEFF6FF),
          ),
          _buildTile(
            context,
            title: 'Instagram',
            subtitle: 'Instagram DMs',
            asset: 'assets/images/inst.png',
            onTap: onTapInst,
            tileColor: const Color(0xFFFDF2F8),
          ),
          _buildTile(
            context,
            title: 'WhatsApp',
            subtitle: 'WhatsApp business messages',
            asset: 'assets/images/whatsapp.png',
            onTap: onTapWhatsapp,
            tileColor: const Color(0xFFF0FDF4),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String asset,
    required VoidCallback onTap,
    required Color tileColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: tileColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Image.asset(asset, fit: BoxFit.contain),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: Color(0xFF9CA3AF)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
