import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/errors/failures.dart';
import '../../widgets/layout/bottom_nav_bar.dart';
import 'add_chat_label_screen.dart';
import 'chat_room.dart';
import 'widgets/filter_chats_by_media_options_dialog.dart';
import 'widgets/get_user_status_dialog.dart';
import 'widgets/filter_chat_by_user.dart';
import 'widgets/user_chat_data.dart';
import '../../widgets/premium_loading_overlay.dart';
import '../../../core/utils/helper_functions.dart';
import '../../../data/models/chat_detail_model.dart';
import '../../../domain/repositories/chat_repository.dart';
import '../../../presentation/providers/chat_subscription_provider.dart';
import '../../../core/di/injection_container.dart' as di;

class AllChatsScreen extends StatefulWidget {
  const AllChatsScreen({super.key});

  @override
  State<AllChatsScreen> createState() => _AllChatsScreenState();
}

// Tab options for the top tab bar
const _kTabFilters = ['all', 'active', 'unread'];

class _AllChatsScreenState extends State<AllChatsScreen>
    with SingleTickerProviderStateMixin {
  late ChatRepository _chatRepository;
  ChatSubscriptionProvider? _subscriptionProvider;
  late TabController _tabController;

  List<ChatDetail> _chats = [];
  bool _isLoading = false;
  String? _error;
  String? _agentId;
  String? _nextCursor;
  bool _hasNextPage = false;
  bool _isSearchVisible = false;
  bool _isInitialized = false;
  bool _listenerAdded = false;
  String _selectedSource = 'all'; // 'all', 'facebook', 'instagram', 'whatsapp'
  String _selectedFilter = 'all'; // 'all', 'active', 'unread'
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String? _loginAgentName;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _selectedFilter = _kTabFilters[_tabController.index];
        });
        _loadChats(reset: true);
      }
    });
    _loadUserData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _subscriptionProvider = context.read<ChatSubscriptionProvider>();

      if (!_listenerAdded && _subscriptionProvider != null) {
        _subscriptionProvider!.addListener(_handleSubscriptionUpdate);
        _listenerAdded = true;
      }

      _checkAndSubscribe();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isInitialized) {
      _chatRepository = di.sl<ChatRepository>();
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _searchDebounce?.cancel();
    if (_listenerAdded && _subscriptionProvider != null) {
      _subscriptionProvider!.removeListener(_handleSubscriptionUpdate);
    }
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      setState(() {
        _agentId = userData['id']?.toString() ?? userData['agentId']?.toString();
        _loginAgentName = userData['name']?.toString() ?? userData['username']?.toString();
      });
      if (_agentId != null) {
        _loadChats();
      }
    }
  }

  Future<void> _loadChats({bool reset = true}) async {
    if (_agentId == null || !_isInitialized || _isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
      if (reset) {
        _chats = [];
        _nextCursor = null;
      }
    });

    final result = await _chatRepository.getLastChatBySourceWithPagination(
      source: _selectedSource,
      agentId: _agentId!,
      limit: 10,
      cursor: reset ? null : _nextCursor,
      query: _searchController.text,
      filter: _selectedFilter == 'all' ? '' : _selectedFilter,
    );

    result.fold(
      (failure) {
        setState(() {
          _error = _mapFailureToMessage(failure);
          _isLoading = false;
        });
      },
      (response) {
        setState(() {
          if (reset) {
            _chats = response.chatDetails;
          } else {
            _chats.addAll(response.chatDetails);
          }
          _nextCursor = response.nextCursor;
          _hasNextPage = response.hasNextPage;
          _isLoading = false;
        });
      },
    );
  }

  String _mapFailureToMessage(dynamic failure) {
    if (failure is ServerFailure) return failure.message;
    if (failure is NetworkFailure) return 'No internet connection';
    return 'An unexpected error occurred';
  }

  Future<void> _checkAndSubscribe() async {
    final provider = _subscriptionProvider;
    if (!mounted || provider == null) return;

    if (!provider.isConnected) {
      await provider.setAvailable(true);
    }
  }

  bool _matchesSourceFilter(ChatDetail chat) {
    if (_selectedSource == 'all') return true;
    return (chat.source ?? '').toLowerCase() == _selectedSource.toLowerCase();
  }

  void _handleSubscriptionUpdate() {
    final provider = _subscriptionProvider;
    if (!mounted || provider == null) return;

    final newChats = provider.newChats;
    final inboxUpdate = provider.latestInboxUpdate;
    final latestMessage = provider.latestChatMessage;

    setState(() {
      // 1) New inboxes (inboxdetailadded → chat_update)
      if (newChats.isNotEmpty) {
        for (var newChat in newChats) {
          // 🔹 Respect current source filter like web tabs
          if (!_matchesSourceFilter(newChat)) {
            continue;
          }

          final exists = _chats.any((chat) => chat.id == newChat.id);
          if (!exists) {
            _chats.insert(0, newChat);
          } else {
            final index = _chats.indexWhere((chat) => chat.id == newChat.id);
            if (index != -1) {
              _chats[index] = newChat;
              final updated = _chats.removeAt(index);
              _chats.insert(0, updated);
            }
          }
        }
        provider.clearNewChats();
      }

      // 2) Inbox detail changed (last message, read flag, etc.)
      if (inboxUpdate != null) {
        final inboxId = inboxUpdate['inboxId']?.toString();
        int chatIndex = -1;

        if (inboxId != null) {
          // 🔹 Match by inbox id (like React: current.id === inboxdetailchanged.inboxId)
          chatIndex = _chats.indexWhere((chat) => chat.id == inboxId);
        }

        // Optional fallback: if this inbox wasn't in list but belongs to this agent, add it
        if (chatIndex == -1) {
          final eventAgentId = inboxUpdate['agentId']?.toString();
          if (eventAgentId != null &&
              (eventAgentId == _agentId || eventAgentId == provider.agentId)) {
            try {
              final map = Map<String, dynamic>.from(inboxUpdate);
              if (map['inboxId'] != null) {
                map['id'] = map['inboxId'].toString();
              }
              final chat = ChatDetail.fromJson(map);
              if (_matchesSourceFilter(chat)) {
                _chats.insert(0, chat);
              }
            } catch (e, st) {
              debugPrint('❌ [AllChatsScreen] Failed to build ChatDetail from inboxUpdate: $e\n$st');
            }
            provider.clearLatestInboxUpdate();
            return;
          }
        }

        if (chatIndex != -1) {
          final existingChat = _chats[chatIndex];
          _chats[chatIndex] = ChatDetail(
            id: existingChat.id,
            source: existingChat.source,
            messagetimestamp:
            inboxUpdate['messagetimestamp']?.toString() ?? existingChat.messagetimestamp,
            customerName: existingChat.customerName,
            customerPicture: existingChat.customerPicture,
            read: inboxUpdate['read'] is int
                ? inboxUpdate['read']
                : (inboxUpdate['read'] == '1' ||
                inboxUpdate['read'] == true
                ? 1
                : 0),
            chatorder: existingChat.chatorder,
            salesDone: existingChat.salesDone,
            customerId: existingChat.customerId,
            pageId: existingChat.pageId,
            pageName: existingChat.pageName,
            accesstoken: existingChat.accesstoken,
            agentId: existingChat.agentId,
            messagetext:
            inboxUpdate['messagetext']?.toString() ?? existingChat.messagetext,
            messageId:
            inboxUpdate['messageId']?.toString() ?? existingChat.messageId,
            labels: existingChat.labels,
          );

          final updated = _chats.removeAt(chatIndex);
          _chats.insert(0, updated);
        }

        provider.clearLatestInboxUpdate();
      }

      // 3) New message (chatdetailadded) per inbox
      if (latestMessage != null) {
        String? inboxId = latestMessage['inbox_id']?.toString();
        int chatIndex = -1;

        if (inboxId != null && inboxId.isNotEmpty) {
          chatIndex = _chats.indexWhere((chat) => chat.id == inboxId);
        }

        if (chatIndex == -1) {
          final customerId = latestMessage['customerId']?.toString();
          final pageId = latestMessage['pageId']?.toString();

          if (customerId != null && pageId != null) {
            chatIndex = _chats.indexWhere(
                  (chat) => chat.customerId == customerId && chat.pageId == pageId,
            );
          }
        }

        if (chatIndex != -1) {
          final existingChat = _chats[chatIndex];
          _chats[chatIndex] = ChatDetail(
            id: existingChat.id,
            source: existingChat.source,
            messagetimestamp:
            latestMessage['messagetimestamp']?.toString() ??
                DateTime.now().millisecondsSinceEpoch.toString(),
            customerName: existingChat.customerName,
            customerPicture: existingChat.customerPicture,
            read: 0, // unread on new message
            chatorder: existingChat.chatorder,
            salesDone: existingChat.salesDone,
            customerId: existingChat.customerId,
            pageId: existingChat.pageId,
            pageName: existingChat.pageName,
            accesstoken: existingChat.accesstoken,
            agentId: existingChat.agentId,
            messagetext:
            latestMessage['messagetext']?.toString() ?? existingChat.messagetext,
            messageId:
            latestMessage['messageId']?.toString() ?? existingChat.messageId,
            labels: existingChat.labels,
          );

          final updated = _chats.removeAt(chatIndex);
          _chats.insert(0, updated);
        }

        provider.clearLatestChatMessage();
      }
    });
  }


  String _getFilterDisplayName() {
    String sourceName = '';
    switch (_selectedSource.toLowerCase()) {
      case 'facebook':
        sourceName = 'Facebook';
        break;
      case 'instagram':
        sourceName = 'Instagram';
        break;
      case 'whatsapp':
        sourceName = 'WhatsApp';
        break;
      default:
        sourceName = 'All Sources';
    }

    String filterName = '';
    switch (_selectedFilter.toLowerCase()) {
      case 'active':
        filterName = 'Active';
        break;
      case 'unread':
        filterName = 'Unread';
        break;
      default:
        filterName = 'All Status';
    }

    if (_selectedSource == 'all' && _selectedFilter == 'all') return 'All Chats';
    if (_selectedSource == 'all') return filterName;
    if (_selectedFilter == 'all') return sourceName;
    return '$sourceName ($filterName)';
  }

  String _formatTimestamp(String timestamp) {
    try {
      final date = DateTime.fromMillisecondsSinceEpoch(int.parse(timestamp));
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return timestamp;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.lightGrey,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Premium Header ──────────────────────────────────
                  _buildHeader(),
                  // ── Search Bar ──────────────────────────────────────
                  if (_isSearchVisible)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        decoration: InputDecoration(
                          hintText: 'Search chats...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close, size: 20),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onSearchChanged('');
                                    setState(() {});
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  // ── Tab Bar ─────────────────────────────────────────
                  _buildTabBar(),
                  // ── Source filter chip row ───────────────────────────
                  if (_selectedSource != 'all') _buildSourceBadge(),
                  // ── Chat List ────────────────────────────────────────
                  Expanded(child: _buildChatList()),
                ],
              ),
              PremiumLoadingOverlay(
                isVisible: _isLoading && _chats.isEmpty,
                message: "Syncing your conversations...",
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _loadChats(reset: true),
          backgroundColor: const Color(0xFF6B21A8),
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.sync_rounded, color: Colors.white),
        ),
        bottomNavigationBar: CustomBottomNavBar(selectedIndex: 1),
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Chats',
            style: TextStyle(
              color: Color(0xFF1B1B1B),
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          Row(
            children: [
              _headerActionBtn(
                icon: Icons.search_rounded,
                onTap: () => setState(() => _isSearchVisible = !_isSearchVisible),
              ),
              const SizedBox(width: 12),
              _headerActionBtn(
                icon: Icons.access_time_rounded,
                onTap: () => _showStatusBottomSheet(context),
                iconColor: (_subscriptionProvider?.isAvailable ?? false) ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 12),
              _headerActionBtn(
                icon: Icons.more_vert_rounded,
                onTap: () => _showfilterBottomSheet(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String query) {
    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      _loadChats(reset: true);
    });
  }

  Widget _headerActionBtn({required IconData icon, required VoidCallback onTap, Color? iconColor}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Icon(icon, color: iconColor ?? const Color(0xFF374151), size: 20),
      ),
    );
  }

  // ─── Tab Bar ──────────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          _tabItem(title: 'All', index: 0),
          const SizedBox(width: 8),
          _tabItem(title: 'Active', index: 1),
          const SizedBox(width: 8),
          _tabItem(title: 'Unread', index: 2),
        ],
      ),
    );
  }

  Widget _tabItem({required String title, required int index}) {
    final isSelected = _tabController.index == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _tabController.index = index;
          _selectedFilter = _kTabFilters[index];
        });
        _loadChats(reset: true);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6B21A8) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(24),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF6B21A8).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF6B7280),
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ─── Source Badge ─────────────────────────────────────────────────────────
  Widget _buildSourceBadge() {
    return Container(
      color: const Color(0xFFF5F7FA),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FE),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _getFilterDisplayName(),
                  style: const TextStyle(
                    color: Color(0xFF6D28D9),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () {
                    setState(() => _selectedSource = 'all');
                    _loadChats(reset: true);
                  },
                  child: const Icon(Icons.close_rounded, size: 14, color: Color(0xFF6D28D9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Chat List ────────────────────────────────────────────────────────────
  Widget _buildChatList() {
    if (_isLoading && _chats.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF6B21A8)),
      );
    }

    if (_error != null && _chats.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_rounded, color: Colors.grey, size: 48),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loadChats,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B21A8),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_chats.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline_rounded, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text(
              'No chats found',
              style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric( vertical: 8),
      itemCount: _chats.length + (_hasNextPage ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _chats.length) {
          Future.microtask(() => _loadChats(reset: false));
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(color: Color(0xFF6B21A8)),
            ),
          );
        }

        final chat = _chats[index];
        final isUnread = chat.read == 0;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatRoomScreen(
                  inboxId: chat.id,
                  source: chat.source,
                  customerName: chat.customerName,
                  customerPicture: chat.customerPicture,
                  customerId: chat.customerId,
                  pageId: chat.pageId,
                  pageName: chat.pageName,
                  accesstoken: chat.accesstoken,
                  salesDone: chat.salesDone,
                ),
              ),
            );
          },
          child: UserChatData(
            userName: chat.customerName,
            image: chat.customerPicture ?? 'assets/images/male.png',
            mediaIcon: 'assets/images/set.png',
            description: chat.messagetext ?? '',
            unreadCount: isUnread ? '1' : '0',
            messTime: _formatTimestamp(chat.messagetimestamp),
            status: chat.salesDone != null ? 'Done' : 'Active',
            tags: chat.labels != null
                ? chat.labels!.split(',').where((t) => t.isNotEmpty).toList()
                : [],
            source: chat.source,
            isRead: chat.read == 1,
            isSalesDone: chat.salesDone != null && chat.salesDone!.isNotEmpty,
          ),
        );
      },
    );
  }

  void _showStatusBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return const GetUserStatusDialog();
      },
    );
  }

  void _showfilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return FilterChatsByMediaOptionsDialog(
          onTapAll: () {
            Navigator.pop(context);
            setState(() {
              _selectedSource = 'all';
              _selectedFilter = 'all';
            });
            _loadChats(reset: true);
          },
          onTapActive: () {
            Navigator.pop(context);
            setState(() {
              _selectedFilter = 'active';
            });
            _loadChats(reset: true);
          },
          onTapUnread: () {
            Navigator.pop(context);
            setState(() {
              _selectedFilter = 'unread';
            });
            _loadChats(reset: true);
          },
          onTapMessenger: () {
            Navigator.pop(context);
            setState(() {
              _selectedSource = 'facebook';
            });
            _loadChats(reset: true);
          },
          onTapInst: () {
            Navigator.pop(context);
            setState(() {
              _selectedSource = 'instagram';
            });
            _loadChats(reset: true);
          },
          onTapWhatsapp: () {
            Navigator.pop(context);
            setState(() {
              _selectedSource = 'whatsapp';
            });
            _loadChats(reset: true);
          },
          onTapLabel: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const ChatLabelScreen(),
              ),
            );
          },
          onTapDone: () {
            Navigator.pop(context);
            setState(() {
              _selectedFilter = 'done'; // Assuming 'done' might be used for salesDone
            });
            _loadChats(reset: true);
          },
        );
      },
    );
  }

  void _showUserBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return const FilterChatByUser();
      },
    );
  }
}