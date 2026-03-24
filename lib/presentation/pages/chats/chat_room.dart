import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:kuikwit/core/di/injection_container.dart' as di;
import 'package:kuikwit/presentation/providers/chat_room_provider.dart';
import 'package:kuikwit/presentation/providers/chat_subscription_provider.dart';

import '../../../data/models/chat_detail_model.dart';
import '../../../domain/repositories/chat_repository.dart';
import '../../../domain/repositories/notification_repository.dart';
import 'widgets/audio_player_widget.dart';
import 'widgets/chat_app_bar.dart';
import 'widgets/chat_input_field.dart';
import 'widgets/add_phone_number_dialog.dart';
import 'widgets/message_bubble.dart';
import 'widgets/move_transfer_chat_dialog.dart';
import 'widgets/video_player_widget.dart';

class ChatRoomScreen extends StatefulWidget {
  final String? inboxId;
  final String? source;
  final String? customerName;
  final String? customerPicture;
  final String? customerId;
  final String? pageId;
  final String? pageName;
  final String? accesstoken;
  final String? salesDone;

  const ChatRoomScreen({
    super.key,
    this.inboxId,
    this.source,
    this.customerName,
    this.customerPicture,
    this.customerId,
    this.pageId,
    this.pageName,
    this.accesstoken,
    this.salesDone,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  late ChatRoomProvider _provider;
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchMode = false;

  StreamSubscription<Map<String, dynamic>>? _subscription;

  @override
  void initState() {
    super.initState();

    ChatSubscriptionProvider.currentActiveChatId = widget.inboxId;

    _provider = ChatRoomProvider(
      chatRepository: di.sl<ChatRepository>(),
      notificationRepository: di.sl<NotificationRepository>(),
      inboxId: widget.inboxId ?? '',
      source: widget.source ?? '',
      customerName: widget.customerName,
      customerId: widget.customerId,
      pageId: widget.pageId,
      accesstoken: widget.accesstoken,
    );

    _provider.init(widget.salesDone ?? '');

    // 🔹 Ensure subscription is active and listen to events
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      final subProvider = context.read<ChatSubscriptionProvider>();
      
      // Ensure we are connected
      if (!subProvider.isConnected) {
        subProvider.setAvailable(true);
      }

      // Re-fetch stream after ensuring connection if needed, 
      // but broadcast stream should be available if service is initialized
      final stream = subProvider.subscriptionStream;

      if (stream != null) {
        _subscription = stream.listen((data) {
          if (!mounted) return;

          final type = data['type'] as String? ?? '';
          final payload = data['data'];

          debugPrint('📩 [ChatRoom] Received subscription event: $type');
          _provider.handleSubscriptionEvent(type, payload);
        });
      } else {
        debugPrint('⚠️ [ChatRoom] Subscription stream is null even after ensuring connection');
      }
    });
  }

  @override
  void dispose() {
    ChatSubscriptionProvider.currentActiveChatId = null;
    _subscription?.cancel();
    _provider.dispose();
    _messageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearchMode() {
    setState(() {
      _isSearchMode = !_isSearchMode;
      if (!_isSearchMode) {
        _searchController.clear();
        _provider.filterMessages('');
      }
    });
  }

  void _showImageFullScreen(String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(
              child: url.startsWith('http')
                  ? CachedNetworkImage(imageUrl: url)
                  : Image.file(File(url)),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Media rendering. Treats `thumb`/emoji/sticker like images.
  Widget _buildMediaWidget(String type, String url, bool isOutgoing) {
    final lower = type.toLowerCase();

    if (lower == 'image' ||
        lower == 'thumb' ||
        lower == 'sticker' ||
        lower == 'emoji') {
      return GestureDetector(
        onTap: () => _showImageFullScreen(url),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: url.startsWith('http')
              ? CachedNetworkImage(
            imageUrl: url,
            width: 150,
            height: 150,
            fit: BoxFit.cover,
            placeholder: (_, __) =>
            const Center(child: CircularProgressIndicator()),
            errorWidget: (_, __, ___) =>
            const Icon(Icons.broken_image),
          )
              : Image.file(
            File(url),
            width: 150,
            height: 150,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else if (lower == 'video') {
      return VideoPlayerWidget(videoUrl: url);
    } else if (lower == 'audio' || lower == 'voice') {
      return AudioPlayerWidget(audioUrl: url, isOutgoing: isOutgoing);
    }

    // For unsupported types, render nothing
    return const SizedBox.shrink();
  }

  void _showTransferMoveOptionBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => MoveTransferChatDialog(
        onTapClosedChat: () async {
          final success = await _provider.moveToDone();
          if (success && mounted) Navigator.pop(context);
        },
        onTapSalesDone: () async {
          final success = await _provider.markAsSalesDone();
          if (success && mounted) Navigator.pop(context);
        },
        onTapTransferChat: () {
          Navigator.pop(context);
          // Transfer chat navigation goes here
        },
        isSalesDone: _provider.isSalesDone,
      ),
    );
  }

  void _showMediaPickerBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Text(
                  'Share Content',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildMediaOption(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      color: Colors.blue.shade600,
                      bgColor: Colors.blue.shade50,
                      onTap: () => _pickMedia('image'),
                    ),
                    _buildMediaOption(
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      color: Colors.teal.shade600,
                      bgColor: Colors.teal.shade50,
                      onTap: () => _pickMedia('camera'),
                    ),
                    // If backend supports direct video uploads, uncomment:
                    // _buildMediaOption(
                    //   icon: Icons.videocam_rounded,
                    //   label: 'Video',
                    //   color: Colors.red.shade600,
                    //   bgColor: Colors.red.shade50,
                    //   onTap: () => _pickMedia('video'),
                    // ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMediaOption({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: () {
            Navigator.pop(context);
            onTap();
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF4B5563),
          ),
        ),
      ],
    );
  }

  Future<void> _pickMedia(String type) async {
    try {
      final picker = ImagePicker();
      XFile? file;

      if (type == 'image') {
        file = await picker.pickImage(source: ImageSource.gallery);
      } else if (type == 'camera') {
        file = await picker.pickImage(source: ImageSource.camera);
      } else if (type == 'video') {
        file = await picker.pickVideo(source: ImageSource.gallery);
      }

      if (file != null) {
        _provider.sendMediaMessage(file: file, type: type);
      }
    } catch (e) {
      debugPrint('Error picking media: $e');
    }
  }



  void _showAddNumberDialog() {
    showDialog(
      context: context,
      builder: (context) => AddPhoneNumberDialog(
        onSave: (country, phone, label) {
          debugPrint('Adding phone number: $phone ($label) from $country');
          // In a real app, you would call an API here
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Phone number $phone added successfully')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          body: Column(
            children: [
              Consumer<ChatRoomProvider>(
                builder: (context, provider, _) => ChatAppBar(
                  customerName: widget.customerName,
                  customerPicture: widget.customerPicture,
                  pageName: widget.pageName,
                  inboxId: widget.inboxId,
                  source: widget.source,
                  customerId: widget.customerId,
                  isSalesDone: false,
                  isSearchMode: _isSearchMode,
                  onBackTap: () => Navigator.pop(context),
                  onSearchTap: () {
                    setState(() {
                      _isSearchMode = !_isSearchMode;
                    });
                  },
                  onMoreTap:_showTransferMoveOptionBottomSheet,
                  onAddTap: _showAddNumberDialog,
                ),
              ),
              if (_isSearchMode)
                Container(
                  margin:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1F2937),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search in chat...',
                      hintStyle: const TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: Color(0xFF9CA3AF),
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: Color(0xFF9CA3AF),
                        ),
                        onPressed: _toggleSearchMode,
                      ),
                      border: InputBorder.none,
                      contentPadding:
                      const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onChanged: _provider.filterMessages,
                  ),
                ),
              Expanded(
                child: Consumer<ChatRoomProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading && provider.messages.isEmpty) {
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            const Color(0xFF8B5CF6),
                          ),
                        ),
                      );
                    }

                    if (provider.error != null &&
                        provider.messages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 48,
                              color: Color(0xFFEF4444),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Oops! ${provider.error}',
                              style: const TextStyle(
                                color: Color(0xFF4B5563),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    if (provider.filteredMessages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 48,
                                color: const Color(0xFF8B5CF6)
                                    .withOpacity(0.4),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No messages yet',
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final messages = provider.filteredMessages;

                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      itemCount: messages.length + 1,
                      itemBuilder: (context, index) {
                        if (index == messages.length) {
                          // Top of the list (since it's reversed)
                          final firstMsg = messages.last;
                          String startedTime = "unknown";
                          try {
                            final date = DateTime.fromMillisecondsSinceEpoch(int.parse(firstMsg.messagetimestamp));
                            startedTime = DateFormat('hh:mm a').format(date);
                          } catch (_) {}

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Divider(color: Colors.grey.withOpacity(0.2))),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: Text(
                                        "Chat started: Today, $startedTime",
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey.withOpacity(0.6),
                                        ),
                                      ),
                                    ),
                                    Expanded(child: Divider(color: Colors.grey.withOpacity(0.2))),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }

                        final message = messages[index];

                        // Find replied message if any
                        ChatMessage? repliedMsg;
                        if (message.replyId != null &&
                            message.replyId!.isNotEmpty) {
                          try {
                            repliedMsg = provider.messages.firstWhere(
                                  (m) =>
                              m.id == message.replyId ||
                                  (m.messageId != null &&
                                      m.messageId == message.replyId),
                            );
                          } catch (_) {}
                        }

                        return MessageBubble(
                          message: message,
                          customerPicture: widget.customerPicture,
                          searchQuery: _searchController.text,
                          onImageTap: _showImageFullScreen,
                          buildMediaWidget: _buildMediaWidget,
                          onReply: () => provider.setReplyMessage(message),
                          repliedMessage: repliedMsg, isLastInGroup: false, showAvatar: false,
                        );
                      },
                    );
                  },
                ),
              ),
              Consumer<ChatRoomProvider>(
                builder: (context, provider, _) => ChatInputField(
                  controller: _messageController,
                  replyMessage: provider.replyToMessage,
                  onCancelReply: () => provider.setReplyMessage(null),
                  onAttachmentTap: _showMediaPickerBottomSheet,
                  onSendTap: () {
                    final text = _messageController.text;
                    if (text.trim().isNotEmpty) {
                      _messageController.clear();
                      _provider.sendMessage(text);
                    }
                  },
                  onCannedResponseTap: (resp) =>
                  _messageController.text = resp,
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}