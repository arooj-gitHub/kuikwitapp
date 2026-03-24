import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/helper_functions.dart';
import '../../providers/canned_responses_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/premium_loading_overlay.dart';
import '../../widgets/error_widget.dart' as custom_error_widget;
import 'add_canned_response_screen.dart';
import 'edit_canned_response.dart';

class CannedResponsesScreen extends StatefulWidget {
  const CannedResponsesScreen({super.key});

  @override
  State<CannedResponsesScreen> createState() => _CannedResponsesScreenState();
}

class _CannedResponsesScreenState extends State<CannedResponsesScreen> {
  String? _mainSuperAdminId;
  String? _agentId;
  final String _type = 'all';
  final TextEditingController _searchController = TextEditingController();
  String? _userPicture;
  String? _userName;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      setState(() {
        _mainSuperAdminId = userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString();
        _agentId = userData['id']?.toString();
        _userPicture = userData['picture']?.toString();
        _userName = userData['username']?.toString() ?? userData['name']?.toString();
      });

      if (_mainSuperAdminId != null && _mainSuperAdminId!.isNotEmpty && _agentId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.read<CannedResponsesProvider>().loadCannedResponses(
                  mainSuperAdminId: _mainSuperAdminId!,
                  agentId: _agentId!,
                  type: _type,
                  search: _searchController.text.isEmpty ? null : _searchController.text,
                );
          }
        });
      }
    }
  }

  void _onSearchChanged(String value) {
    if (_mainSuperAdminId != null && _agentId != null) {
      context.read<CannedResponsesProvider>().loadCannedResponses(
            mainSuperAdminId: _mainSuperAdminId!,
            agentId: _agentId!,
            type: _type,
            search: value.isEmpty ? null : value,
          );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showEditResponseDialog(dynamic response) {
    final TextEditingController shortController = TextEditingController(text: response.short);
    final TextEditingController longController = TextEditingController(text: response.long);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFFF3F4F6),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Edit Response',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SHORT NAME',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey[400], letterSpacing: 1.0),
                    ),
                    TextField(
                      controller: shortController,
                      style: const TextStyle(fontSize: 15, color: Color(0xFF1F2937), fontWeight: FontWeight.w600),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const Divider(height: 24),
                    Text(
                      'RESPONSE TEXT',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey[400], letterSpacing: 1.0),
                    ),
                    TextField(
                      controller: longController,
                      maxLines: 4,
                      style: const TextStyle(fontSize: 14, color: Color(0xFF4B5563)),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B21A8), Color(0xFF3B82F6)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                child: ElevatedButton(
                  onPressed: () async {
                    if (shortController.text.trim().isNotEmpty && longController.text.trim().isNotEmpty) {
                      final success = await context.read<CannedResponsesProvider>().updateExistingCannedResponse(
                            id: response.id.toString(),
                            short: shortController.text.trim(),
                            long: longController.text.trim(),
                            type: response.type,
                          );
                      if (success && mounted) {
                        Navigator.pop(context);
                        _onSearchChanged(_searchController.text);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Update Response',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModernTypeToggle(String label, IconData icon, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4D1277) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF4D1277) : const Color(0xFFE5E7EB),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFF4D1277),
              size: 14,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[600],
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteResponseDialog(dynamic response) {
    showDialog(
      context: context,
      builder: (context) => Dialog(backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Color(0xFFEF4444), size: 32),
              ),
              const SizedBox(height: 24),
              const Text(
                'Delete Response?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
              ),
              const SizedBox(height: 12),
              Text(
                'Are you sure you want to delete the response "${response.short}"? This action cannot be undone.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280), height: 1.5),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    final success = await context.read<CannedResponsesProvider>().deleteExistingCannedResponse(id: response.id.toString());
                    if (success && mounted) {
                      Navigator.pop(context);
                      _onSearchChanged(_searchController.text);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1F2937),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text('Delete Response', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel', style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CannedResponsesProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              Column(
                children: [
                  CustomAppBar(
                      title: 'Canned Responses',
                      onBackPressed: () => Navigator.pop(context),
                      rightWidget: CircleAvatar(
                        radius: 18,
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
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              )
                            : null,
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
                                border: Border.all(color: const Color(0xFFE5E9F0), width: 1),
                              ),
                              child: TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: 'Search responses...',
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
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                                onChanged: _onSearchChanged,
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Create New Response Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const AddCannedResponseScreen(),
                                    ),
                                  ).then((result) {
                                    if (result == true && _mainSuperAdminId != null && _agentId != null) {
                                      provider.loadCannedResponses(
                                        mainSuperAdminId: _mainSuperAdminId!,
                                        agentId: _agentId!,
                                        type: _type,
                                        search: _searchController.text.isEmpty ? null : _searchController.text,
                                      );
                                    }
                                  });
                                },
                                icon: const Icon(Icons.add, color: Colors.white, size: 20),
                                label: const Text(
                                  'Create New Response',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4D1277),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                              ),
                            ),

                            // Responses List
                            _buildContent(provider),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              PremiumLoadingOverlay(
                isVisible: provider.isLoading,
                message: "Loading canned responses...",
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(CannedResponsesProvider provider) {
    if (provider.isLoading && provider.responses.isEmpty) {
      return const Center(child: LoadingWidget());
    }

    if (provider.error != null && provider.responses.isEmpty) {
      return custom_error_widget.AppErrorWidget(
        message: provider.error!,
        onRetry: () {
          if (_mainSuperAdminId != null && _agentId != null) {
            provider.loadCannedResponses(
              mainSuperAdminId: _mainSuperAdminId!,
              agentId: _agentId!,
              type: _type,
              search: _searchController.text.isEmpty ? null : _searchController.text,
            );
          }
        },
      );
    }

    if (provider.responses.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'No canned responses found',
            style: TextStyle(
              color: Color(0xFF838383),
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.responses.length,
      itemBuilder: (context, index) {
        final response = provider.responses[index];
        // Determine if it's personal or generic based on response type
        final isPersonal = response.type == 'personal' || 
                          response.type == 'my_response' || 
                          response.type.isEmpty;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(35),
            border: Border.all(color:AppColors.darkGrey,width:0.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showEditResponseDialog(response),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            response.long,
                            style: const TextStyle(
                              color: Color(0xFF1A1A1A),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            response.short,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Edit Icon
                    IconButton(
                      onPressed: () => _showEditResponseDialog(response),
                      icon: Icon(
                        Icons.edit,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),
                    // Delete Icon
                    IconButton(
                      onPressed: () => _showDeleteResponseDialog(response),
                      icon: Icon(
                        Icons.delete_outline,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
