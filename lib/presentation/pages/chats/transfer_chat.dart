import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/utils/helper_functions.dart';
import '../../../data/datasources/chat_remote_datasource.dart';
import '../../../domain/repositories/notification_repository.dart';
import '../../../presentation/providers/users_provider.dart';


class TransferChatScreen extends StatefulWidget {
  final String? inboxId;
  final String? agentId;

  const TransferChatScreen({
    super.key,
    this.inboxId,
    this.agentId,
  });

  @override
  State<TransferChatScreen> createState() => _TransferChatScreenState();
}

class _TransferChatScreenState extends State<TransferChatScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedUserId;
  String? _selectedUserName;
  String? _mainSuperAdminId;
  String? _loginAgentName;
  final bool _isLoading = false;
  bool _isTransferring = false;
  late ChatRemoteDataSource _chatDataSource;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _chatDataSource = ChatRemoteDataSourceImpl(
        clientFactory: () => GraphQLProvider.of(context).value,
      );
      _isInitialized = true;
    }
    if (_mainSuperAdminId != null) {
      _loadUsers();
    }
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      setState(() {
        _mainSuperAdminId = userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString();
        _loginAgentName = userData['name']?.toString() ?? userData['username']?.toString() ?? 'Unknown';
      });
    }
  }

  Future<void> _loadUsers() async {
    if (_mainSuperAdminId == null) return;

    final usersProvider = Provider.of<UsersProvider>(context, listen: false);
    await usersProvider.loadUsers(
      panelType: 'SUPERADMIN',
      mainSuperAdminId: _mainSuperAdminId!,
      deletedUsersOnly: 2,
      reset: true,
    );
  }

  Future<void> _searchUsers(String query) async {
    if (_mainSuperAdminId == null) return;

    final usersProvider = Provider.of<UsersProvider>(context, listen: false);
    usersProvider.searchUsers(
      query,
      panelType: 'SUPERADMIN',
      mainSuperAdminId: _mainSuperAdminId!,
    );
  }

  Future<void> _transferChat() async {
    if (widget.inboxId == null || widget.agentId == null || _selectedUserId == null || _selectedUserName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a user to transfer to'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      setState(() {
        _isTransferring = true;
      });

      debugPrint('📞 [TransferChat] Calling transferChat API...');
      final success = await _chatDataSource.transferChat(
        inboxId: widget.inboxId!,
        agentId: widget.agentId!,
        transferAgentId: _selectedUserId!,
        loginAgentName: _loginAgentName ?? 'Unknown',
        transferAgentName: _selectedUserName!,
      );

      debugPrint('✅ [TransferChat] transferChat API response: $success');

      if (success && mounted) {
        // Send notification to the target agent
        try {
          final notificationRepo = Provider.of<NotificationRepository>(context, listen: false);
          await notificationRepo.sendNotification(
            userId: _selectedUserId!,
            title: 'New Chat Transferred',
            body: 'Agent $_loginAgentName transferred a chat to you.',
            data: {
              'type': 'chat_transferred',
              'inboxId': widget.inboxId,
              'transferredBy': _loginAgentName,
            },
          );
          debugPrint('✅ [TransferChat] Notification sent to $_selectedUserId');
        } catch (e) {
          debugPrint('⚠️ [TransferChat] Failed to send notification: $e');
          // Don't fail the whole operation if notification fails
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chat transferred successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('❌ [TransferChat] Error in _transferChat: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to transfer chat: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isTransferring = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xfffff5f6f5),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              height: 56,
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        child: const Icon(
                          Icons.arrow_back,
                          color: Color(0xff272525),
                          size: 20,
                        ),
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Transfer Chat",
                        style: TextStyle(
                          color: Color(0xff272525),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      // Search functionality
                    },
                    child: Image.asset(
                      "assets/images/search.png",
                      height: 24,
                      width: 24,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search users...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) {
                  if (value.isEmpty) {
                    _loadUsers();
                  } else {
                    _searchUsers(value);
                  }
                },
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              flex: 10,
              child: Consumer<UsersProvider>(
                builder: (context, usersProvider, child) {
                  if (usersProvider.isLoading && usersProvider.users.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (usersProvider.error != null && usersProvider.users.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            usersProvider.error!,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _loadUsers,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (usersProvider.users.isEmpty) {
                    return const Center(
                      child: Text('No users found'),
                    );
                  }

                  return ListView.builder(
                    itemCount: usersProvider.users.length,
                    itemBuilder: (context, index) {
                      final user = usersProvider.users[index];
                      final isSelected = _selectedUserId == user.id;
                      
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedUserId = user.id;
                            _selectedUserName = user.name ?? user.username ?? 'Unknown';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                          color: isSelected ? const Color(0xFFE8E8E8) : Colors.white,
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: const Color(0xFFE8E8E8),
                                backgroundImage: user.picture != null && user.picture!.isNotEmpty
                                    ? CachedNetworkImageProvider(user.picture!)
                                    : const AssetImage("assets/images/male.png") as ImageProvider,
                                onBackgroundImageError: (_, __) {},
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.name ?? user.username ?? 'Unknown',
                                      style: const TextStyle(
                                        color: Color(0xff272525),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    Text(
                                      user.designation?.name ?? 'User',
                                      style: const TextStyle(
                                        color: Color(0xff838383),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle,
                                  color: Color(0xff4D1277),
                                  size: 24,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ElevatedButton(
                  onPressed: _isTransferring ? null : _transferChat,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ).copyWith(
                    backgroundColor: WidgetStateProperty.resolveWith<Color>(
                      (states) => Colors.transparent,
                    ),
                    elevation: WidgetStateProperty.all(0),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: _isTransferring
                          ? Colors.grey
                          : const Color(0xff4D1277),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      alignment: Alignment.center,
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width,
                        minHeight: 45,
                      ),
                      child: _isTransferring
                          ? const SizedBox(
                              height: 25,
                              width: 25,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              "Transfer",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
