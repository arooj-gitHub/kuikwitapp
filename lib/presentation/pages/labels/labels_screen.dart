import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/helper_functions.dart';
import '../../providers/labels_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/premium_loading_overlay.dart';
import '../../widgets/error_widget.dart' as custom_error_widget;

class LabelsScreen extends StatefulWidget {
  const LabelsScreen({super.key});

  @override
  State<LabelsScreen> createState() => _LabelsScreenState();
}

class _LabelsScreenState extends State<LabelsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _labelController = TextEditingController();
  int? _mainSuperAdminId;
  String? _agentId;
  String? _author;
  final String _type = 'all';
  String _selectedType = 'personal'; // For creating new label
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      setState(() {
        _mainSuperAdminId = int.parse(userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString() ?? '0');
        _agentId = userData['id']?.toString();
        _author = userData['email'] ?? userData['username'] ?? 'Unknown';
      });

      if (_mainSuperAdminId != null && _agentId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.read<LabelsProvider>().loadLabels(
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
      context.read<LabelsProvider>().loadLabels(
            mainSuperAdminId: _mainSuperAdminId!,
            agentId: _agentId!,
            type: _type,
            search: value.isEmpty ? null : value,
          );
    }
  }

  Future<void> _createLabel() async {
    if (_labelController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a label name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_mainSuperAdminId == null || _agentId == null || _author == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load user data. Please login again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    final provider = context.read<LabelsProvider>();
    final success = await provider.addNewLabel(
      mainSuperAdminId: _mainSuperAdminId!,
      agentId: _agentId!,
      type: _selectedType,
      label: _labelController.text.trim(),
      author: _author!,
    );

    setState(() {
      _isCreating = false;
    });

    if (success && mounted) {
      _labelController.clear();
      // Refresh list
      provider.loadLabels(
        mainSuperAdminId: _mainSuperAdminId!,
        agentId: _agentId!,
        type: _type,
        search: _searchController.text.isEmpty ? null : _searchController.text,
      );
    }
  }

  void _showEditLabelDialog(dynamic label) {
    final TextEditingController editController = TextEditingController(text: label.label);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;

        return AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.only(bottom: bottomInset),
          child: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  /// Drag Handle
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// Title
                  const Text(
                    'Edit Label',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// Input Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// Label
                        Text(
                          'LABEL NAME',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade400,
                            letterSpacing: 1.0,
                          ),
                        ),

                        const SizedBox(height: 12),

                        /// TextField
                        TextField(
                          controller: editController,
                          autofocus: true,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF1F2937),
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  /// Update Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () async {
                      /*  final success = await updateLabel();

                        if (success && context.mounted) {
                          Navigator.pop(context);
                          _onSearchChanged(_searchController.text);
                        }*/
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4D1277),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'Update Changes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );

  }

  Widget _buildModernTypeToggle(String label, IconData icon, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140, // As per image width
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
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[600],
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteLabelDialog(dynamic label) {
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
                'Delete Label?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
              ),
              const SizedBox(height: 12),
              Text(
                'You\'ll permanently lose this label "${label.label}". Are you sure you want to proceed?',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280), height: 1.5),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    final success = await context.read<LabelsProvider>().deleteLabel(labelId: label.id.toString());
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
                  child: const Text('Delete Label', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

  String _formatDate(String? timestamp) {
    if (timestamp == null || timestamp.isEmpty) return 'N/A';
    try {
      final date = DateTime.fromMillisecondsSinceEpoch(int.parse(timestamp));
      final now = DateTime.now();
      final difference = now.difference(date);
      
      if (difference.inDays == 0) {
        return 'Created today';
      } else if (difference.inDays == 1) {
        return '1d ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return DateFormat('dd MMM').format(date);
      }
    } catch (e) {
      return timestamp;
    }
  }

  IconData _getLabelIcon(String labelName) {
    final lower = labelName.toLowerCase();
    if (lower.contains('follow') || lower.contains('up')) {
      return Icons.bookmark;
    } else if (lower.contains('ship') || lower.contains('deliver')) {
      return Icons.local_shipping;
    } else if (lower.contains('vip') || lower.contains('client')) {
      return Icons.favorite;
    } else if (lower.contains('urgent') || lower.contains('support')) {
      return Icons.headset;
    } else {
      return Icons.label;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LabelsProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              Column(
                children: [
                  CustomAppBar(
                    title: 'Labels',
                    onBackPressed: () => Navigator.pop(context),
                    rightWidget: Stack(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4D1277).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.description,
                            color: Color(0xFF4D1277),
                            size: 20,
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4D1277),
                              shape: BoxShape.circle,
                            ),
                          ),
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
                              border: Border.all(color: const Color(0xFFE5E9F0), width: 1),
                            ),
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Search labels...',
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
                          const SizedBox(height: 24),
                          // Add New Label Section
                          const Row(
                            children: [
                              Icon(
                                Icons.add,
                                color: Color(0xFF1A1A1A),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Add New Label',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Label Name Input
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE5E9F0), width: 1),
                            ),
                            child: TextField(
                              controller: _labelController,
                              decoration: InputDecoration(
                                hintText: 'Enter label name...',
                                hintStyle: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Type Toggle Buttons
                          Row(
                            children: [
                              Expanded(
                                child: _buildTypeToggle(
                                  'Personal',
                                  Icons.person,
                                  _selectedType == 'personal',
                                  () => setState(() => _selectedType = 'personal'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildTypeToggle(
                                  'Generic',
                                  Icons.public,
                                  _selectedType == 'generic',
                                  () => setState(() => _selectedType = 'generic'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Create Label Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isCreating ? null : _createLabel,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4D1277),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: _isCreating
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : const Text(
                                      'Create Label',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 32),
                          // All Labels Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'All Labels',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${provider.labels.length} items',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // Labels List
                          _buildLabelsList(provider),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              PremiumLoadingOverlay(
                isVisible: provider.isLoading,
                message: "Syncing labels...",
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTypeToggle(
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4D1277) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF4D1277) : const Color(0xFFE5E9F0),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey[600],
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabelsList(LabelsProvider provider) {
    if (provider.isLoading && provider.labels.isEmpty) {
      return const Center(child: LoadingWidget());
    }

    if (provider.error != null && provider.labels.isEmpty) {
      return custom_error_widget.AppErrorWidget(
        message: provider.error!,
        onRetry: () {
          if (_mainSuperAdminId != null && _agentId != null) {
            provider.loadLabels(
              mainSuperAdminId: _mainSuperAdminId!,
              agentId: _agentId!,
              type: _type,
              search: _searchController.text.isEmpty ? null : _searchController.text,
            );
          }
        },
      );
    }

    if (provider.labels.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'No labels found',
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
      itemCount: provider.labels.length,
      itemBuilder: (context, index) {
        final label = provider.labels[index];
        final isPersonal = label.type == 'personal';
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E9F0), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Left Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getLabelIcon(label.label),
                    color: Colors.grey[600],
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label.label,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${isPersonal ? 'Personal' : 'Generic'} • ${_formatDate(label.createdAt)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Edit Icon
                IconButton(
                  icon: Icon(
                    Icons.edit,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                  onPressed: () => _showEditLabelDialog(label),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                // Delete Icon
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                  onPressed: () => _showDeleteLabelDialog(label),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
