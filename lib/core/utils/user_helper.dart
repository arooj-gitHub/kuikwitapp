import 'dart:convert';

/// Helper class for user-related utility functions
class UserHelper {
  UserHelper._();

  /// Parse ID array string from backend (JSON or comma-separated)
  static List<String> parseIdArrayString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return [];
    
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .map((e) => e?.toString() ?? '')
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (_) {
      // Some backends store as comma-separated string; try fallback
      final cleaned = raw
          .replaceAll('[', '')
          .replaceAll(']', '')
          .replaceAll('"', '');
      return cleaned
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }

  /// Normalize status string to standard format
  static String normalizeStatus(String? status) {
    if (status == null || status.isEmpty) {
      return 'Active';
    }
    final normalized = status.toLowerCase();
    if (normalized == 'active') {
      return 'Active';
    } else if (normalized == 'inactive') {
      return 'Inactive';
    } else if (normalized == 'away') {
      return 'Away';
    }
    return 'Active';
  }

  /// Convert status string to API value
  static int statusToApiValue(String status) {
    switch (status) {
      case 'Active':
        return 0;
      case 'Inactive':
        return 1;
      case 'Away':
        return 2;
      default:
        return 0;
    }
  }

  /// Get user initials from name
  static String getInitials(String name) {
    if (name.isEmpty) return 'U';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  /// Build chat channels map from pages data
  static Map<String, Map<String, dynamic>> buildChatChannelsMap(
    List<Map<String, dynamic>> pages,
  ) {
    final Map<String, Map<String, dynamic>> channels = {};
    for (final p in pages) {
      final name = p['name']?.toString() ?? 'Unknown';
      final source = p['source']?.toString() ?? 'facebook';
      final pageId = p['pageId']?.toString() ?? '';
      channels[name] = {
        'source': source,
        'interactionType': 'Both',
        'expanded': false,
        'pageId': pageId,
      };
    }
    return channels;
  }

  /// Available user statuses
  static const List<String> availableStatuses = ['Active', 'Inactive', 'Away'];
}
