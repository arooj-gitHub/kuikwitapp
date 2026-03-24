import 'package:flutter/material.dart';

class PageSelectionList extends StatelessWidget {
  final List<Map<String, dynamic>> availablePages;
  final Set<String> selectedPageIds;
  final bool isEditMode;
  final ValueChanged<String> onPageToggled;

  const PageSelectionList({
    super.key,
    required this.availablePages,
    required this.selectedPageIds,
    required this.isEditMode,
    required this.onPageToggled,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Channels (Assigned only)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 12),
        ...availablePages.map((p) {
          final pageId = p['pageId']?.toString() ?? '';
          final name = p['name']?.toString() ?? 'Unknown';
          final source = p['source']?.toString() ?? 'facebook';
          final selected = selectedPageIds.contains(pageId);
          
          return CheckboxListTile(
            value: selected,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            title: Row(
              children: [
                Icon(
                  _getSourceIcon(source),
                  color: _getSourceColor(source),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            subtitle: Text(
              pageId,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF838383),
              ),
            ),
            onChanged: isEditMode
                ? (val) {
                    if (val != null) {
                      onPageToggled(pageId);
                    }
                  }
                : null,
          );
        }),
        const Divider(height: 24),
      ],
    );
  }
}
