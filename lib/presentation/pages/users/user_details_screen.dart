import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../domain/entities/app_user.dart';
import '../../widgets/custom_app_bar.dart';
import '../../../core/utils/helper_functions.dart';

class UserDetailsScreen extends StatefulWidget {
  final AppUser user;

  const UserDetailsScreen({
    super.key,
    required this.user,
  });

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  bool _isEditMode = false;
  bool _chatChannelsExpanded = true;
  final TextEditingController _chatLimitController = TextEditingController();
  final TextEditingController _commentLimitController = TextEditingController();
  String _selectedStatus = 'Active';
  final List<String> _statuses = ['Active', 'Inactive', 'Away'];
  bool _isLoadingAssignedPages = false;
  bool _isLoadingAllPages = false;
  bool _isSaving = false;
  String? _pageLoadError;
  
  // Chat channel data structure
  final Map<String, Map<String, dynamic>> _chatChannels = {};

  // Selected pageIds for updateuser mutation
  final Set<String> _selectedPageIds = <String>{};
  final Set<String> _selectedCommentPageIds = <String>{};

  // Available pages loaded when entering edit mode
  List<Map<String, dynamic>> _availablePages = [];

  @override
  void initState() {
    super.initState();
    _chatLimitController.text = widget.user.agentlimitchatassign.toString();
    _commentLimitController.text = widget.user.agentcommentlimit.toString();
    _selectedStatus = _normalizeStatus(widget.user.status);
    
    // Use post-frame callback to avoid dependOnInheritedWidgetOfExactType error during initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadAssignedPages();
      }
    });
  }

  List<String> _parseIdArrayString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty).toList();
      }
    } catch (_) {
      // Some backends store as comma-separated string; try fallback
      final cleaned = raw.replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
      return cleaned
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }

  Future<void> _loadAssignedPages() async {
    setState(() {
      _isLoadingAssignedPages = true;
      _pageLoadError = null;
    });

    try {
      // Prefer pagesIdArray; if empty fall back to commentPages
      final pageIds = _parseIdArrayString(widget.user.pagesIdArray);
      final commentPageIds = _parseIdArrayString(widget.user.commentPages);

      _selectedPageIds
        ..clear()
        ..addAll(pageIds);
      _selectedCommentPageIds
        ..clear()
        ..addAll(commentPageIds.isNotEmpty ? commentPageIds : pageIds);

      if (pageIds.isEmpty && commentPageIds.isEmpty) {
        // Nothing assigned
        setState(() {
          _chatChannels.clear();
        });
        return;
      }

      final idArray = (pageIds.isNotEmpty ? pageIds : commentPageIds);

      const String getSpecificPagesQuery = r'''
        query getSpecificPages($idArray: [ID!]) {
          getSpecificPages(idArray: $idArray) {
            success
            error
            result {
              id
              name
              pageId
              source
              __typename
            }
            __typename
          }
        }
      ''';

      final client = GraphQLProvider.of(context).value;
      final result = await client.query(
        QueryOptions(
          document: gql(getSpecificPagesQuery),
          variables: {'idArray': idArray},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getSpecificPages'];
      final success = data?['success'] == true || data?['success'] == 1;
      if (!success) {
        throw Exception(data?['error']?.toString() ?? 'Failed to load assigned pages');
      }

      final pages = (data?['result'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();

      // Build chat channels map keyed by page name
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

      setState(() {
        _chatChannels
          ..clear()
          ..addAll(channels);
      });
    } catch (e) {
      setState(() {
        _pageLoadError = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingAssignedPages = false;
        });
      }
    }
  }

  Future<void> _loadAllPagesForEdit() async {
    setState(() {
      _isLoadingAllPages = true;
      _pageLoadError = null;
    });

    final client = GraphQLProvider.of(context).value;
    
    try {
      final userData = await HelperFunctions.getUserData();
      final mainSuperAdminIdStr =
          userData?['mainSuperAdminId']?.toString() ?? widget.user.mainSuperAdminId?.toString() ?? widget.user.id;
      final mainSuperAdminId = int.tryParse(mainSuperAdminIdStr);
      if (mainSuperAdminId == null) {
        throw Exception('Invalid mainSuperAdminId');
      }

      const String getAllPagesQuery = r'''
        query getAllPages($mainSuperAdminId: ID!, $source: String!, $onlySelected: Boolean) {
          getAllPages(mainSuperAdminId: $mainSuperAdminId, source: $source, onlySelected: $onlySelected) {
            success
            error
            result {
              id
              name
              pageId
              accesstoken
              source
              __typename
            }
            __typename
          }
        }
      ''';

      final result = await client.query(
        QueryOptions(
          document: gql(getAllPagesQuery),
          variables: {'mainSuperAdminId': mainSuperAdminId, 'source': 'all', 'onlySelected': true},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getAllPages'];
      final success = data?['success'] == true || data?['success'] == 1;
      if (!success) {
        throw Exception(data?['error']?.toString() ?? 'Failed to load channels');
      }

      final pages = (data?['result'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      setState(() {
        _availablePages = pages;
      });
    } catch (e) {
      setState(() {
        _pageLoadError = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingAllPages = false;
        });
      }
    }
  }

  String _normalizeStatus(String? status) {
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

  @override
  void dispose() {
    _chatLimitController.dispose();
    _commentLimitController.dispose();
    super.dispose();
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  int _statusToApiValue(String status) {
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

  Future<void> _saveChanges() async {
    setState(() {
      _isSaving = true;
      _pageLoadError = null;
    });

    final client = GraphQLProvider.of(context).value;
    try {
      final userData = await HelperFunctions.getUserData();
      final mainSuperAdminIdStr =
          userData?['mainSuperAdminId']?.toString() ?? widget.user.mainSuperAdminId?.toString() ?? widget.user.id;
      final mainSuperAdminId = int.tryParse(mainSuperAdminIdStr);

      const String updateUserMutation = r'''
        mutation UpdateUser(
          $id: ID!,
          $username: String,
          $pseudonym: String,
          $picture: String,
          $number: String,
          $status: ID,
          $agentlimitchatassign: Int,
          $agentcommentlimit: Int,
          $pages: [String],
          $commentPages: [String],
          $plans: String,
          $mainSuperAdminId: ID
        ) {
          updateuser(
            id: $id
            username: $username
            pseudonym: $pseudonym
            picture: $picture
            number: $number
            status: $status
            agentlimitchatassign: $agentlimitchatassign
            agentcommentlimit: $agentcommentlimit
            pages: $pages
            commentPages: $commentPages
            plans: $plans
            mainSuperAdminId: $mainSuperAdminId
          ) {
            success
            result
            error
            __typename
          }
        }
      ''';

      final variables = {
        'id': widget.user.id,
        'status': _statusToApiValue(_selectedStatus),
        'agentlimitchatassign': int.tryParse(_chatLimitController.text) ?? widget.user.agentlimitchatassign,
        'agentcommentlimit': int.tryParse(_commentLimitController.text) ?? widget.user.agentcommentlimit,
        'pages': _selectedPageIds.toList(),
        'commentPages': _selectedCommentPageIds.toList(),
        'mainSuperAdminId': mainSuperAdminId ?? int.tryParse(widget.user.id),
        // Keep existing values unless you add UI fields for them:
        'username': widget.user.username,
        'pseudonym': widget.user.pseudonym,
        'picture': widget.user.picture,
        'number': widget.user.number,
        'plans': (userData?['plans']?.toString() ?? 'freetrial'),
      };

      final result = await client.mutate(
        MutationOptions(
          document: gql(updateUserMutation),
          variables: variables,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['updateuser'];
      final success = data?['success'] == 1 || data?['success'] == true;
      if (!success) {
        throw Exception(data?['error']?.toString() ?? 'Failed to update user');
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User details updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {
        _isEditMode = false;
      });
      // Refresh assigned pages display
      await _loadAssignedPages();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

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
    final roleName = widget.user.designation?.name ?? widget.user.jobTitle ?? 'User';
    final isSuperadmin = roleName.toLowerCase().contains('superadmin') || roleName.toLowerCase().contains('admin');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          CustomAppBar(
              title: 'User Details',
              onBackPressed: () => Navigator.pop(context),
            ),
          Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // User Profile Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF4D1277).withOpacity(0.1),
                            const Color(0xFF6B2C91).withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE5E9F0), width: 1),
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 35,
                            backgroundColor: const Color(0xFF4D1277),
                            backgroundImage: widget.user.picture != null
                                ? NetworkImage(widget.user.picture!)
                                : null,
                            child: widget.user.picture == null
                                ? Text(
                                    _getInitials(widget.user.name),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.user.username.isNotEmpty
                                ? widget.user.username
                                : widget.user.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                         
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF4D1277),
                                  Color(0xFF6B2C91),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              roleName.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.phone,
                                size: 18,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.user.number ?? '03023030204',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.email,
                                size: 18,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.user.email,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF4D1277),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Edit Info Section
                    Container(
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Edit Info',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                              Switch(
                                value: _isEditMode,
                                onChanged: (value) {
                                  setState(() {
                                    _isEditMode = value;
                                  });
                                  if (value) {
                                    _loadAllPagesForEdit();
                                  }
                                },
                                activeThumbColor: const Color(0xFF4D1277),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Chat Limit
                          const Text(
                            'Chat limit',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _chatLimitController,
                            enabled: _isEditMode,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE5E9F0)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE5E9F0)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFF4D1277), width: 2),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE5E9F0)),
                              ),
                              fillColor: _isEditMode ? Colors.white : const Color(0xFFF5F7FA),
                              filled: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Concurrent chats',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Comment Limit
                          const Text(
                            'Comment limit',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _commentLimitController,
                            enabled: _isEditMode,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE5E9F0)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE5E9F0)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFF4D1277), width: 2),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE5E9F0)),
                              ),
                              fillColor: _isEditMode ? Colors.white : const Color(0xFFF5F7FA),
                              filled: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Concurrent comments',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Select Status
                          const Text(
                            'Select status',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedStatus,
                            isDense: true,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE5E9F0)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE5E9F0)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFF4D1277), width: 2),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE5E9F0)),
                              ),
                              fillColor: _isEditMode ? Colors.white : const Color(0xFFF5F7FA),
                              filled: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                            items: _statuses.map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: status == 'Active'
                                            ? Colors.green
                                            : status == 'Away'
                                                ? Colors.orange
                                                : Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      status,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: _isEditMode
                                ? (value) {
                                    if (value != null) {
                                      setState(() {
                                        _selectedStatus = value;
                                      });
                                    }
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Chat Channels Section
                    Container(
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
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _chatChannelsExpanded = !_chatChannelsExpanded;
                              });
                            },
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
                                  _chatChannelsExpanded
                                      ? Icons.remove
                                      : Icons.add,
                                  color: const Color(0xFF64748B),
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                          if (_chatChannelsExpanded) ...[
                            const SizedBox(height: 20),
                            if (_isLoadingAssignedPages || _isLoadingAllPages) ...[
                              const Center(child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(),
                              )),
                            ],
                            if (_pageLoadError != null) ...[
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  _pageLoadError!,
                                  style: const TextStyle(color: Colors.red, fontSize: 12),
                                ),
                              )
                            ],
                            if (_isEditMode && _availablePages.isNotEmpty) ...[
                              const Text(
                                'Select Channels (Assigned only)',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
                              ),
                              const SizedBox(height: 12),
                              ..._availablePages.map((p) {
                                final pageId = p['pageId']?.toString() ?? '';
                                final name = p['name']?.toString() ?? 'Unknown';
                                final source = p['source']?.toString() ?? 'facebook';
                                final selected = _selectedPageIds.contains(pageId);
                                return CheckboxListTile(
                                  value: selected,
                                  dense: true,
                                  controlAffinity: ListTileControlAffinity.leading,
                                  title: Row(
                                    children: [
                                      Icon(_getSourceIcon(source), color: _getSourceColor(source), size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(name, style: const TextStyle(fontSize: 13))),
                                    ],
                                  ),
                                  subtitle: Text(pageId, style: const TextStyle(fontSize: 11, color: Color(0xFF838383))),
                                  onChanged: (val) {
                                    if (!_isEditMode) return;
                                    setState(() {
                                      if (val == true) {
                                        _selectedPageIds.add(pageId);
                                        _selectedCommentPageIds.add(pageId);
                                      } else {
                                        _selectedPageIds.remove(pageId);
                                        _selectedCommentPageIds.remove(pageId);
                                      }
                                    });
                                  },
                                );
                              }),
                              const Divider(height: 24),
                            ],
                            ..._chatChannels.entries.map((entry) {
                              final channelName = entry.key;
                              final channelData = entry.value;
                              final source = channelData['source'] as String;
                              final interactionType = channelData['interactionType'] as String;
                              final isExpanded = channelData['expanded'] as bool;

                              return _buildChannelItem(
                                channelName,
                                source,
                                interactionType,
                                isExpanded,
                                (newType) {
                                  setState(() {
                                    _chatChannels[channelName]!['interactionType'] = newType;
                                  });
                                },
                                () {
                                  setState(() {
                                    _chatChannels[channelName]!['expanded'] =
                                        !_chatChannels[channelName]!['expanded']!;
                                  });
                                },
                              );
                            }),
                            if (_chatChannels.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  'No Page has been assigned yet.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE5E9F0)),
                            ),
                            child: TextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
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
                              onPressed: (_isEditMode && !_isSaving) ? _saveChanges : null,
                              icon: const Icon(Icons.lock, size: 18),
                              label: const Text(
                                'Save Changes',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                                disabledBackgroundColor: Colors.grey[300],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildChannelItem(
    String channelName,
    String source,
    String interactionType,
    bool isExpanded,
    Function(String) onInteractionTypeChanged,
    VoidCallback onToggleExpanded,
  ) {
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
                  _buildRadioOption(
                    'Reply Only',
                    interactionType == 'Reply Only',
                    () => onInteractionTypeChanged('Reply Only'),
                  ),
                  const SizedBox(height: 8),
                  _buildRadioOption(
                    'Comment Only',
                    interactionType == 'Comment Only',
                    () => onInteractionTypeChanged('Comment Only'),
                  ),
                  const SizedBox(height: 8),
                  _buildRadioOption(
                    'Both',
                    interactionType == 'Both',
                    () => onInteractionTypeChanged('Both'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRadioOption(String label, bool isSelected, VoidCallback onTap) {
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

