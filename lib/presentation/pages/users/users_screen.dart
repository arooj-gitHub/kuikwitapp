import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/users_provider.dart';
import '../../widgets/layout/bottom_nav_bar.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/premium_loading_overlay.dart';
import '../../widgets/error_widget.dart' as custom_error_widget;
import '../../../core/utils/helper_functions.dart';
import '../../../domain/entities/app_user.dart';
import 'package:intl/intl.dart';
import 'dialogs/invite_user_dialog.dart';
import 'dialogs/share_invite_dialog.dart';
import 'dialogs/create_team_dialog.dart';
import 'dialogs/add_member_dialog.dart';
import 'user_details_screen.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String? _panelType;
  String? _mainSuperAdminId;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  String? _userPicture;
  String? _userName;
  late TabController _tabController;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabChange);
    _loadUserData();
  }

  void _handleTabChange() {
    setState(() {
      _selectedTabIndex = _tabController.index;
    });
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      setState(() {
        _panelType = userData['designation']?['paneltype'] ?? 'SUPERADMIN';
        _mainSuperAdminId = userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString();
        _userPicture = userData['picture']?.toString();
        _userName = userData['username']?.toString() ?? userData['name']?.toString();
      });

      // Ensure we have valid data before making API call
      if (_mainSuperAdminId != null && _mainSuperAdminId!.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            final provider = context.read<UsersProvider>();
            provider.loadUsers(
              panelType: _panelType ?? 'SUPERADMIN',
              mainSuperAdminId: _mainSuperAdminId!,
              deletedUsersOnly: null, // null means show non-deleted users
              reset: true,
            );
          }
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to load user data. Please login again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    _searchController.dispose();
    _hidePopup();
    super.dispose();
  }

  void _showAddUserPopup() {
    if (_overlayEntry != null) {
      _hidePopup();
      return;
    }

    _overlayEntry = OverlayEntry(
      builder: (context) => GestureDetector(
        onTap: () => _hidePopup(),
        child: Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(color: Colors.transparent),
              ),
              Positioned(
                width: 200,
                child: CompositedTransformFollower(
                  link: _layerLink,
                  showWhenUnlinked: false,
                  offset: const Offset(0, 50),
                  child: GestureDetector(
                    onTap: () {}, // Prevent closing when tapping inside
                    child: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPopupMenuItem(
                              icon: Icons.person_add,
                              title: 'Invite User',
                              onTap: () {
                                _hidePopup();
                                _handleInviteUser();
                              },
                            ),
                            const Divider(height: 1),
                            _buildPopupMenuItem(
                              icon: Icons.group_add,
                              title: 'Add Member',
                              onTap: () {
                                _hidePopup();
                                _handleAddMember();
                              },
                            ),
                            const Divider(height: 1),
                            _buildPopupMenuItem(
                              icon: Icons.share,
                              title: 'Share Invite',
                              onTap: () {
                                _hidePopup();
                                _handleShareInvite();
                              },
                            ),
                            const Divider(height: 1),
                            _buildPopupMenuItem(
                              icon: Icons.groups,
                              title: 'Create Team',
                              onTap: () {
                                _hidePopup();
                                _handleCreateTeam();
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hidePopup() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Widget _buildPopupMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF4D1277)),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF272525),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleInviteUser() async {
    final result = await showDialog(
      context: context,
      builder: (context) => const InviteUserDialog(),
    );

    // Refresh user list if invite was successful
    if (result == true && mounted) {
      final provider = context.read<UsersProvider>();
      provider.loadUsers(
        panelType: _panelType,
        mainSuperAdminId: _mainSuperAdminId,
        reset: true,
      );
    }
  }

  void _handleShareInvite() {
    showDialog(
      context: context,
      builder: (context) => const ShareInviteDialog(),
    );
  }

  void _handleAddMember() async {
    final result = await showDialog(
      context: context,
      builder: (context) => const AddMemberDialog(),
    );

    if (result == true && mounted) {
      final provider = context.read<UsersProvider>();
      provider.loadUsers(
        panelType: _panelType,
        mainSuperAdminId: _mainSuperAdminId,
        reset: true,
      );
    }
  }

  void _handleCreateTeam() {
    showDialog(
      context: context,
      builder: (context) => const CreateTeamDialog(),
    );
  }

  String _formatDate(String timestamp) {
    try {
      final date = DateTime.fromMillisecondsSinceEpoch(int.parse(timestamp));
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return timestamp;
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  Color _getRoleColor(String roleName) {
    final role = roleName.toLowerCase();
    if (role.contains('superadmin') || role.contains('admin')) {
      return const Color(0xFF4D1277); // Purple
    } else if (role.contains('editor')) {
      return const Color(0xFFFF6B35); // Orange
    } else {
      return const Color(0xFFE5E9F0); // Light grey
    }
  }

  Color _getRoleTextColor(String roleName) {
    final role = roleName.toLowerCase();
    if (role.contains('superadmin') || role.contains('admin')) {
      return Colors.white;
    } else if (role.contains('editor')) {
      return const Color(0xFFFF6B35); // Orange
    } else {
      return const Color(0xFF1A1A1A); // Dark grey
    }
  }

  List<AppUser> _getFilteredUsers(List<AppUser> allUsers) {
    switch (_selectedTabIndex) {
      case 0: // All Users
        return allUsers;
      case 1: // Active Users
        return allUsers.where((user) => user.status == 'ACTIVE').toList();
      case 2: // Teams (for now, show all - can be customized later)
        return allUsers;
      default:
        return allUsers;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UsersProvider>(builder: (context, provider, child) {
      final filteredUsers = _getFilteredUsers(provider.users);
      
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // Header Card
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.bolt,
                                      color: Colors.green,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Users',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1A1A1A),
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'View and manage user accounts, roles, and...',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.grey[200],
                              backgroundImage: _userPicture != null && _userPicture!.isNotEmpty
                                  ? NetworkImage(_userPicture!)
                                  : null,
                              child: _userPicture == null || _userPicture!.isEmpty
                                  ? Text(
                                      _userName != null && _userName!.isNotEmpty
                                          ? _userName![0].toUpperCase()
                                          : 'U',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Search Bar
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Search by name or email',
                                hintStyle: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 14,
                                ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: Colors.grey[400],
                                  size: 20,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 16,
                                ),
                              ),
                              onChanged: (value) {
                                if (value.isEmpty) {
                                  provider.loadUsers(
                                    panelType: _panelType,
                                    mainSuperAdminId: _mainSuperAdminId,
                                    reset: true,
                                  );
                                } else {
                                  provider.searchUsers(
                                    value,
                                    panelType: _panelType,
                                    mainSuperAdminId: _mainSuperAdminId,
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Add User Button
                          CompositedTransformTarget(
                            link: _layerLink,
                            child: SizedBox(
                              width: double.infinity,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF4D1277),
                                      Color(0xFF6B2C91),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4D1277).withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    if (_overlayEntry == null) {
                                      _showAddUserPopup();
                                    } else {
                                      _hidePopup();
                                    }
                                  },
                                  icon: Icon(
                                    _overlayEntry == null ? Icons.add : Icons.close,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  label: Text(
                                    _overlayEntry == null ? 'Add User' : 'Close',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Users List
                          if (!provider.isLoading && filteredUsers.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40),
                                child: Text(
                                  'No users found',
                                  style: TextStyle(
                                    color: Color(0xFF838383),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            )
                          else if (provider.error != null && provider.users.isEmpty)
                            custom_error_widget.AppErrorWidget(
                              message: provider.error!,
                              onRetry: () => provider.loadUsers(
                                panelType: _panelType,
                                mainSuperAdminId: _mainSuperAdminId,
                                reset: true,
                              ),
                            )
                          else
                            ...filteredUsers.map((user) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: _buildUserCard(user),
                                )),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              PremiumLoadingOverlay(
                isVisible: provider.isLoading,
                message: "Loading users data...",
              ),
            ],
          ),
        ),
        bottomNavigationBar: CustomBottomNavBar(selectedIndex: 2),
      );
    });
  }

  Widget _buildUserCard(AppUser user) {
    final roleName = user.designation?.name ?? user.jobTitle ?? 'User';
    final isActive = user.status == 'ACTIVE';
    final roleColor = _getRoleColor(roleName);
    final roleTextColor = _getRoleTextColor(roleName);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UserDetailsScreen(user: user),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFFE5E9F0),
                  backgroundImage: user.picture != null ? NetworkImage(user.picture!) : null,
                  child: user.picture == null
                      ? Text(
                          _getInitials(user.name),
                          style: const TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                // Name and Email
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF1A1A1A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Role tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: roleColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    roleName.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: roleTextColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Status Indicator
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive ? Colors.green : const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isActive ? 'Active' : 'Offline',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isActive ? Colors.green : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                // Joined Date
                Text(
                  'Joined: ${_formatDate(user.createdAt)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
