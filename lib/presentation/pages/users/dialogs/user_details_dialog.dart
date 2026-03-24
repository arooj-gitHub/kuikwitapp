import 'package:flutter/material.dart';

import '../../../../domain/entities/app_user.dart';


class UserDetailsDialog extends StatefulWidget {
  final AppUser user;

  const UserDetailsDialog({
    super.key,
    required this.user,
  });

  @override
  State<UserDetailsDialog> createState() => _UserDetailsDialogState();
}

class _UserDetailsDialogState extends State<UserDetailsDialog> {
  bool _isEditMode = false;
  final TextEditingController _chatLimitController = TextEditingController();
  final TextEditingController _commentLimitController = TextEditingController();
  String _selectedStatus = 'Active';
  final List<String> _statuses = ['Active', 'Inactive', 'Away'];

  @override
  void initState() {
    super.initState();
    _chatLimitController.text = widget.user.agentlimitchatassign.toString();
    _commentLimitController.text = widget.user.agentcommentlimit.toString();
    // Normalize status from API (e.g., 'ACTIVE') to dropdown format (e.g., 'Active')
    _selectedStatus = _normalizeStatus(widget.user.status);
  }

  String _normalizeStatus(String? status) {
    if (status == null || status.isEmpty) {
      return 'Active'; // Default
    }
    // Convert API status (e.g., 'ACTIVE', 'INACTIVE', 'AWAY') to dropdown format
    final normalized = status.toLowerCase();
    if (normalized == 'active') {
      return 'Active';
    } else if (normalized == 'inactive') {
      return 'Inactive';
    } else if (normalized == 'away') {
      return 'Away';
    }
    // If status doesn't match, default to 'Active'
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

  void _saveChanges() {
    // TODO: Implement GraphQL mutation to update user details
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('User details updated successfully'),
        backgroundColor: Colors.green,
      ),
    );
    setState(() {
      _isEditMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      alignment: Alignment.centerRight,
      insetPadding: EdgeInsets.only(
        left: MediaQuery.of(context).size.width * 0.3,
        right: 0,
        top: 0,
        bottom: 0,
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.4,
        constraints: const BoxConstraints(maxWidth: 450),
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE8E8E8), width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'User Details',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF272525),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20, color: Color(0xFF838383)),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // User Profile Section
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: const Color(0xFF4D1277),
                            backgroundImage: widget.user.picture != null
                                ? NetworkImage(widget.user.picture!)
                                : null,
                            child: widget.user.picture == null
                                ? Text(
                                    _getInitials(widget.user.name),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.user.username.isNotEmpty
                                ? widget.user.username
                                : widget.user.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF272525),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.user.designation?.name ??
                                widget.user.jobTitle ??
                                'N/A',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF4D1277),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.user.email,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF838383),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Divider(height: 1),

                    // Edit Info Toggle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Edit info',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF272525),
                          ),
                        ),
                        Switch(
                          value: _isEditMode,
                          onChanged: (value) {
                            setState(() {
                              _isEditMode = value;
                            });
                          },
                          activeThumbColor: const Color(0xFF4D1277),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Chat Limit
                    const Text(
                      'Chat limit',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF272525),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _chatLimitController,
                      enabled: _isEditMode,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF4D1277)),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                        ),
                        fillColor: _isEditMode
                            ? Colors.white
                            : const Color(0xFFF5F5F5),
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Concurrent chat',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF838383),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Comment Limit
                    const Text(
                      'Comment limit',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF272525),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _commentLimitController,
                      enabled: _isEditMode,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF4D1277)),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                        ),
                        fillColor: _isEditMode
                            ? Colors.white
                            : const Color(0xFFF5F5F5),
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Concurrent comment',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF838383),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Select Status
                    const Text(
                      'Select status',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF272525),
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedStatus,
                      isDense: true,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF4D1277)),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                        ),
                        fillColor: _isEditMode
                            ? Colors.white
                            : const Color(0xFFF5F5F5),
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: _statuses.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: status == 'Active'
                                      ? Colors.green
                                      : status == 'Away'
                                          ? Colors.orange
                                          : Colors.grey,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                status,
                                style: const TextStyle(fontSize: 12),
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

                    const SizedBox(height: 20),

                    // Chat Channels Section
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE8E8E8)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Color(0xFFE8E8E8),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Chat Channels',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF272525),
                                  ),
                                ),
                                Icon(
                                  Icons.remove,
                                  color: Color(0xFF838383),
                                  size: 18,
                                ),
                              ],
                            ),
                          ),

                          // Content
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'No Page has been assigned yet.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xFF838383),
                                  ),
                                ),
                                if (!_isEditMode) ...[
                                  const SizedBox(height: 6),
                                  const Text(
                                    '(Enter Edit Mode to assign pages.)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF4D1277),
                                    ),
                                  ),
                                ],
                                if (_isEditMode) ...[
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: () {
                                      // TODO: Open page selection dialog
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF4D1277),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: const Text(
                                      'Assign Pages',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_isEditMode) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveChanges,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4D1277),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Save Changes',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
