import 'package:flutter/material.dart';

class ChatChannelItem extends StatelessWidget {
  final String channelName;
  final String source;
  final String interactionType;
  final bool isExpanded;
  final ValueChanged<String> onInteractionTypeChanged;
  final VoidCallback onToggleExpanded;

  const ChatChannelItem({
    super.key,
    required this.channelName,
    required this.source,
    required this.interactionType,
    required this.isExpanded,
    required this.onInteractionTypeChanged,
    required this.onToggleExpanded,
  });

  IconData _getSourceIcon(String source) {
    switch (source.toLowerCase()) {
      case 'facebook':
        return Icons.facebook;
      case 'instagram':
        return Icons.camera_alt;
      case 'whatsapp':
        return Icons.chat_bubble;
      default:
        return Icons.chat;
    }
  }

  Color _getSourceColor(String source) {
    switch (source.toLowerCase()) {
      case 'facebook':
        return const Color(0xFF1877F2);
      case 'instagram':
        return const Color(0xFFE4405F);
      case 'whatsapp':
        return const Color(0xFF25D366);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E9F0)),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onToggleExpanded,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getSourceColor(source).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getSourceIcon(source),
                      color: _getSourceColor(source),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      channelName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: const Color(0xFF64748B),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFE5E9F0)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Interaction Options',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _RadioOption(
                    label: 'Reply Only',
                    isSelected: interactionType == 'Reply Only',
                    onTap: () => onInteractionTypeChanged('Reply Only'),
                  ),
                  const SizedBox(height: 8),
                  _RadioOption(
                    label: 'Comment Only',
                    isSelected: interactionType == 'Comment Only',
                    onTap: () => onInteractionTypeChanged('Comment Only'),
                  ),
                  const SizedBox(height: 8),
                  _RadioOption(
                    label: 'Both',
                    isSelected: interactionType == 'Both',
                    onTap: () => onInteractionTypeChanged('Both'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RadioOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RadioOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? const Color(0xFF4D1277) : const Color(0xFFE5E9F0),
                width: 2,
              ),
              color: isSelected ? const Color(0xFF4D1277) : Colors.transparent,
            ),
            child: isSelected
                ? const Center(
                    child: Icon(
                      Icons.check,
                      size: 12,
                      color: Colors.white,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? const Color(0xFF1A1A1A) : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
}
