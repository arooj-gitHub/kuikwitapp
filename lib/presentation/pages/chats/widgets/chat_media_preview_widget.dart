import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ChatMediaPreviewWidget extends StatelessWidget {
  final XFile mediaFile;
  final String mediaType;
  final VoidCallback onClose;

  const ChatMediaPreviewWidget({
    super.key,
    required this.mediaFile,
    required this.mediaType,
    required this.onClose,
  });

  Widget _buildPreview() {
    if (mediaType == 'image' || mediaType == 'camera') {
      return Image.file(
        File(mediaFile.path),
        width: 60,
        height: 60,
        fit: BoxFit.cover,
      );
    } else if (mediaType == 'video') {
      return Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.play_circle_outline,
          size: 32,
          color: Colors.white,
        ),
      );
    } else if (mediaType == 'audio') {
      return Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.audiotrack,
          size: 32,
          color: Color(0xFF4D1277),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildPreview(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  mediaFile.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  mediaType == 'image' || mediaType == 'camera'
                      ? 'Image'
                      : mediaType == 'video'
                          ? 'Video'
                          : 'Audio',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
