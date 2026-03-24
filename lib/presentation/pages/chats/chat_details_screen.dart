import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/helper_functions.dart';
import '../../../data/datasources/chat_remote_datasource.dart';
import 'chat_history_notes_screen.dart';
import 'twilio_sms_screen.dart';
import '../../../presentation/providers/labels_provider.dart';
import '../../../domain/entities/label.dart';

class ChatDetailsScreen extends StatefulWidget {
  final String? inboxId;
  final String? customerName;
  final String? customerPicture;
  final String? pageName;
  final String? customerId;

  const ChatDetailsScreen({
    super.key,
    this.inboxId,
    this.customerName,
    this.customerPicture,
    this.pageName,
    this.customerId,
  });

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final TextEditingController _chatNotesController = TextEditingController();
  late ChatRemoteDataSource _chatDataSource;
  bool _isInitialized = false;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isSavingReminder = false;
  String? _chatNotes;
  String? _agentId;
  int? _mainSuperAdminId;
  DateTime? _selectedReminderDate;
  List<Label> _chatLabels = [];
  String? _chatLabelsJson;
  bool _hasReminder = false;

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
    if (_mainSuperAdminId != null && _agentId != null && widget.inboxId != null) {
      _loadData();
    }
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      setState(() {
        _mainSuperAdminId = int.tryParse(userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString() ?? '0');
        _agentId = userData['id']?.toString();
      });
    }
  }

  Future<void> _loadData() async {
    if (_mainSuperAdminId == null || _agentId == null || widget.inboxId == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Call all three APIs in parallel
      final results = await Future.wait([
        // 1. Get chat notes
        _chatDataSource.getChatNotes(inboxId: widget.inboxId!),
        // 2. Get chat labels
        _chatDataSource.getChatLabels(inboxId: widget.inboxId!),
        // 3. Get user labels (via provider)
        _loadUserLabels(),
      ]);

      // Process chat notes
      final notes = results[0] as String?;
      if (notes != null && notes.isNotEmpty) {
        try {
          // Parse JSON array to extract the latest note
          final notesList = json.decode(notes) as List;
          if (notesList.isNotEmpty) {
            // Get the last note's chatNote field
            final lastNote = notesList.last as Map<String, dynamic>;
            final chatNoteText = lastNote['chatNote'] as String? ?? '';
            setState(() {
              _chatNotes = notes;
              _chatNotesController.text = chatNoteText;
            });
          }
        } catch (e) {
          // If parsing fails, use the raw string
          setState(() {
            _chatNotes = notes;
            _chatNotesController.text = notes;
          });
        }
      }

      // Process chat labels
      final chatLabels = results[1] as String?;
      setState(() {
        _chatLabelsJson = chatLabels;
      });

      // User labels are already loaded via provider in _loadUserLabels
    } catch (e) {
      debugPrint('❌ [ChatDetails] Error loading data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadUserLabels() async {
    try {
      final labelsProvider = Provider.of<LabelsProvider>(context, listen: false);
      await labelsProvider.loadLabels(
        mainSuperAdminId: _mainSuperAdminId!,
        agentId: _agentId!,
        type: 'all',
      );

      // Get chat labels from the provider
      setState(() {
        _chatLabels = labelsProvider.labels;
      });
    } catch (e) {
      debugPrint('❌ [ChatDetails] Error loading user labels: $e');
    }
  }

  Future<void> _saveChatNotes() async {
    if (widget.inboxId == null || _agentId == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      // Parse existing notes or create new array
      List<Map<String, dynamic>> notesList = [];
      if (_chatNotes != null && _chatNotes!.isNotEmpty) {
        try {
          notesList = List<Map<String, dynamic>>.from(json.decode(_chatNotes!));
        } catch (e) {
          // If parsing fails, create a new list
          notesList = [];
        }
      }

      // Always add a new note entry when saving
      if (_chatNotesController.text.isNotEmpty) {
        final newNote = {
          'id': notesList.length,
          'chatNote': _chatNotesController.text,
          'timeStamp': DateTime.now().millisecondsSinceEpoch,
          'agentId': _agentId,
        };
        notesList.add(newNote);
      }

      // Convert to JSON string
      final chatNoteJson = json.encode(notesList);

      final success = await _chatDataSource.updateChatNote(
        inboxId: widget.inboxId!,
        chatNote: chatNoteJson,
      );

      if (success && mounted) {
        setState(() {
          _chatNotes = chatNoteJson;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chat notes saved successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save chat notes: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _selectReminderDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedReminderDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: _selectedReminderDate != null
            ? TimeOfDay.fromDateTime(_selectedReminderDate!)
            : TimeOfDay.now(),
      );

      if (pickedTime != null) {
        setState(() {
          _selectedReminderDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
        // Automatically save reminder when date/time is selected
        _saveReminder();
      }
    }
  }

  Future<void> _saveReminder() async {
    if (widget.inboxId == null || _selectedReminderDate == null) return;

    setState(() {
      _isSavingReminder = true;
    });

    try {
      // Format date to ISO 8601 string
      final dateTimeString = _selectedReminderDate!.toUtc().toIso8601String();

      final success = await _chatDataSource.addOrUpdateNotification(
        inboxId: widget.inboxId!,
        dateandtime: dateTimeString,
        customerName: widget.customerName,
        customerPicture: widget.customerPicture,
        update: _hasReminder, // Set to true if reminder already exists
      );

      if (success && mounted) {
        setState(() {
          _hasReminder = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_hasReminder ? 'Reminder updated successfully' : 'Reminder set successfully'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save reminder: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSavingReminder = false;
        });
      }
    }
  }

  void _sendMessage() {
    if (widget.customerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Customer ID not found')),
      );
      return;
    }
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TwilioSmsScreen(
          customerId: widget.customerId!,
          customerName: widget.customerName ?? 'Customer',
          customerPicture: widget.customerPicture,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _chatNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length:1,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) => [
                  _buildSliverAppBar(),
                ],
                body: TabBarView(
                  children: [
                    _buildGeneralInfoTab(),

                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildGeneralInfoTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPlatformInfoCard(),
          const SizedBox(height: 20),
          _buildSendMessageSection(),
          const SizedBox(height: 20),
          _buildReminderSection(),
          const SizedBox(height: 20),
          _buildNotesSection(),
          const SizedBox(height: 20),
          _buildLabelsSection(),
        ],
      ),
    );
  }


  Widget _buildSendMessageSection() {
    return _buildCard(
      title: "Send messages",
      icon: Icons.send_rounded,
      trailing: GestureDetector(
        onTap: _sendMessage,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primaryPurple,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryPurple.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Text(
            "Send",
            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      child: const Text(
        "Initiate a direct message to this customer via the connected Twilio platform.",
        style: TextStyle(color: Colors.grey, fontSize: 13),
      ),
    );
  }

  Widget _buildAvatar() {
    bool isInvalid = widget.customerPicture == null || 
                     widget.customerPicture!.isEmpty || 
                     widget.customerPicture == 'assets/images/male.png' || 
                     widget.customerPicture!.toLowerCase() == 'null';

    Widget initialsAvatar = CircleAvatar(
      radius: 35,
      backgroundColor: const Color(0xFF8B5CF6),
      child: Text(
        (widget.customerName ?? 'U').trim().isNotEmpty 
            ? (widget.customerName ?? 'U').trim().substring(0, (widget.customerName ?? 'U').trim().length >= 2 ? 2 : 1).toUpperCase()
            : 'U',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    if (isInvalid) return initialsAvatar;

    if (!widget.customerPicture!.startsWith('http')) {
      return CircleAvatar(
        radius: 35,
        backgroundColor: const Color(0xFFE8E8E8),
        backgroundImage: AssetImage(widget.customerPicture!),
      );
    }

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: widget.customerPicture!,
        width: 70,
        height: 70,
        fit: BoxFit.cover,
        placeholder: (context, url) => initialsAvatar,
        errorWidget: (context, url, error) => initialsAvatar,
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200.0,
      floating: false,
      pinned: true,
      elevation: 0,
      stretch: true,
      backgroundColor: AppColors.primaryPurple,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: Container(
          color: Colors.white,
          child: const TabBar(
            indicatorColor: AppColors.primaryPurple,
            indicatorWeight: 3,
            labelColor: AppColors.primaryPurple,
            unselectedLabelColor: Colors.grey,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            tabs: [
              Tab(text: "General Info"),

            ],
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          alignment: Alignment.center,
          children: [
            // Gradient Background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF6B21A8), Color(0xFF4D1277)],
                ),
              ),
            ),
            // Decorative circles
            Positioned(
              top: -40,
              right: -40,
              child: CircleAvatar(
                radius: 80,
                backgroundColor: Colors.white.withOpacity(0.05),
              ),
            ),
            Positioned(
              bottom: 40,
              left: -20,
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white.withOpacity(0.03),
              ),
            ),
            // Centered Profile Info (Simplified)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                  ),
                  child: _buildAvatar(),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.customerName ?? 'Unknown',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            // Curved bottom
            Positioned(
              bottom: -1,
              child: Container(
                height: 20,
                width: MediaQuery.of(context).size.width,
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlatformInfoCard() {
    return _buildCard(
      title: widget.pageName?.contains('Facebook') == true || widget.pageName?.contains('Test Page') == true ? "Facebook" : "Platform Identity",
      icon: Icons.hub_outlined,
      child: Column(
        children: [
          _buildInfoRow(Icons.person_outline, "Name", widget.customerName ?? 'N/A'),
          const Divider(height: 24, thickness: 0.5),
          _buildInfoRow(Icons.description_outlined, "Page name", widget.pageName ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildReminderSection() {
    return _buildCard(
      title: "Set reminder",
      icon: Icons.timer_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: _selectReminderDate,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  Text(
                    _selectedReminderDate != null
                        ? DateFormat('MMM dd, yyyy  •  hh:mm a').format(_selectedReminderDate!)
                        : 'Select date and time',
                    style: TextStyle(
                      color: _selectedReminderDate != null ? Colors.black87 : Colors.grey[400],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.calendar_today_outlined, size: 20, color: Colors.grey[400]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return _buildCard(
      title: "Chat notes",
      icon: Icons.edit_note_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const SizedBox(height: 16),
          Row(
            children: [
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatHistoryNotesScreen(
                        inboxId: widget.inboxId??"",
                        customerName: widget.customerName??"",
                      ),
                    ),
                  );
                },
                child: const Text(
                  "View all chat notes",
                  style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500, decoration: TextDecoration.underline),
                ),
              ),

            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLabelsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            "Labels",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
          ),
        ),
        Consumer<LabelsProvider>(
          builder: (context, labelsProvider, child) {
            if (labelsProvider.isLoading) {
              return const Center(child: Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(strokeWidth: 2),
              ));
            }

            final labels = labelsProvider.labels;
            if (labels.isEmpty) {
              return const Text('No tags applied', style: TextStyle(color: Colors.grey));
            }

            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: labels.map((label) {
                // Assign colors based on label text to match screenshot style
                Color bgColor;
                Color txtColor;
                
                final l = label.label.toLowerCase();
                if (l.contains('new')) {
                  bgColor = const Color(0xFFE0FDF4); txtColor = const Color(0xFF10B981);
                } else if (l.contains('important')) {
                  bgColor = const Color(0xFFFEF2F2); txtColor = const Color(0xFFEF4444);
                } else if (l.contains('spectrum')) {
                  bgColor = const Color(0xFFEFF6FF); txtColor = const Color(0xFF3B82F6);
                } else if (l.contains('pp drop')) {
                  bgColor = const Color(0xFFFFF7ED); txtColor = const Color(0xFFF97316);
                } else if (l.contains('onc')) {
                  bgColor = const Color(0xFFFEFCE8); txtColor = const Color(0xFFEAB308);
                } else {
                  bgColor = const Color(0xFFF3F4F6); txtColor = const Color(0xFF4B5563);
                }

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    label.label,
                    style: TextStyle(
                      color: txtColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: OutlinedButton.icon(
        onPressed: _sendMessage,
        icon: const Icon(Icons.send_rounded, size: 18),
        label: const Text("Message Customer"),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryPurple,
          side: const BorderSide(color: AppColors.primaryPurple),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // --- Helper Helpers ---

  Widget _buildCard({required String title, required IconData icon, required Widget child, Widget? trailing}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primaryPurple),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
              const Spacer(),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: Colors.grey[600]),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w500),overflow: TextOverflow.ellipsis,),
            SizedBox(width:200,child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF374151)),overflow: TextOverflow.ellipsis,)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

