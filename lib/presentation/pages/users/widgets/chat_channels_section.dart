import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/user_details_provider.dart';
import 'chat_channel_item.dart';
import 'page_selection_list.dart';

class ChatChannelsSection extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final bool isEditMode;
  final Set<String> selectedPageIds;
  final Map<String, Map<String, dynamic>> chatChannels;
  final ValueChanged<String> onPageToggled;
  final void Function(String, String) onChannelInteractionChanged;
  final ValueChanged<String> onChannelToggle;

  const ChatChannelsSection({
    super.key,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.isEditMode,
    required this.selectedPageIds,
    required this.chatChannels,
    required this.onPageToggled,
    required this.onChannelInteractionChanged,
    required this.onChannelToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            isExpanded: isExpanded,
            onToggleExpanded: onToggleExpanded,
          ),
          if (isExpanded) ...[
            const SizedBox(height: 20),
            const _LoadingAndErrorState(),
            if (isEditMode) _PageSelectionSection(
              selectedPageIds: selectedPageIds,
              isEditMode: isEditMode,
              onPageToggled: onPageToggled,
            ),
            _ChannelsList(
              chatChannels: chatChannels,
              onChannelInteractionChanged: onChannelInteractionChanged,
              onChannelToggle: onChannelToggle,
            ),
            if (chatChannels.isEmpty) const _EmptyState(),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onToggleExpanded;

  const _SectionHeader({
    required this.isExpanded,
    required this.onToggleExpanded,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggleExpanded,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Chat Channels',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          Icon(
            isExpanded ? Icons.remove : Icons.add,
            color: const Color(0xFF64748B),
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _LoadingAndErrorState extends StatelessWidget {
  const _LoadingAndErrorState();

  @override
  Widget build(BuildContext context) {
    return Consumer<UserDetailsProvider>(
      builder: (context, provider, child) {
        if (provider.isLoadingAssignedPages || provider.isLoadingAllPages) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (provider.error != null) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              provider.error!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _PageSelectionSection extends StatelessWidget {
  final Set<String> selectedPageIds;
  final bool isEditMode;
  final ValueChanged<String> onPageToggled;

  const _PageSelectionSection({
    required this.selectedPageIds,
    required this.isEditMode,
    required this.onPageToggled,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<UserDetailsProvider>(
      builder: (context, provider, child) {
        if (provider.availablePages.isEmpty) {
          return const SizedBox.shrink();
        }
        return PageSelectionList(
          availablePages: provider.availablePages,
          selectedPageIds: selectedPageIds,
          isEditMode: isEditMode,
          onPageToggled: onPageToggled,
        );
      },
    );
  }
}

class _ChannelsList extends StatelessWidget {
  final Map<String, Map<String, dynamic>> chatChannels;
  final void Function(String, String) onChannelInteractionChanged;
  final ValueChanged<String> onChannelToggle;

  const _ChannelsList({
    required this.chatChannels,
    required this.onChannelInteractionChanged,
    required this.onChannelToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: chatChannels.entries.map((entry) {
        final channelName = entry.key;
        final channelData = entry.value;
        return ChatChannelItem(
          channelName: channelName,
          source: channelData['source'] as String,
          interactionType: channelData['interactionType'] as String,
          isExpanded: channelData['expanded'] as bool,
          onInteractionTypeChanged: (newType) =>
              onChannelInteractionChanged(channelName, newType),
          onToggleExpanded: () => onChannelToggle(channelName),
        );
      }).toList(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        'No Page has been assigned yet.',
        style: TextStyle(
          fontSize: 13,
          color: Colors.grey[600],
        ),
      ),
    );
  }
}
