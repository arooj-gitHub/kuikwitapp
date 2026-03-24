import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kuikwit/core/di/injection_container.dart' as di;
import 'package:kuikwit/domain/repositories/chat_repository.dart';
import '../../../core/utils/helper_functions.dart';

class ChatNote {
  final String id;
  final String title;
  final String content;
  final DateTime timestamp;
  final String? status; // 'critical', 'pending', 'saved', 'draft'
  final List<String> tags;
  final String? agentName;

  ChatNote({
    required this.id,
    required this.title,
    required this.content,
    required this.timestamp,
    this.status,
    this.tags = const [],
    this.agentName,
  });
}

class ChatHistoryNotesScreen extends StatefulWidget {
  final String inboxId;
  final String customerName;

  const ChatHistoryNotesScreen({
    super.key,
    required this.inboxId,
    required this.customerName,
  });

  @override
  State<ChatHistoryNotesScreen> createState() => _ChatHistoryNotesScreenState();
}

class _ChatHistoryNotesScreenState extends State<ChatHistoryNotesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ChatRepository _chatRepository = di.sl<ChatRepository>();
  String _selectedFilter = 'All Insights';
  String _currentAgentName = 'Agent';
  bool _isLoading = true;
  List<ChatNote> _notes = [];
  
  final List<String> _filters = ['All Insights', 'Critical', 'Pending', 'Archived'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadAgentInfo(),
      _fetchNotes(),
    ]);
    setState(() => _isLoading = false);
  }

  Future<void> _loadAgentInfo() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      _currentAgentName = userData['name']?.toString() ?? userData['username']?.toString() ?? 'Agent';
    }
  }

  Future<void> _fetchNotes() async {
    final result = await _chatRepository.getChatNotes(inboxId: widget.inboxId);
    result.fold(
      (failure) {
        debugPrint('❌ Error fetching notes: ${failure}');
      },
      (notesJson) {
        if (notesJson != null && notesJson.isNotEmpty) {
          try {
            final List<dynamic> decoded = json.decode(notesJson);
            _notes = decoded.map((item) {
              return ChatNote(
                id: item['id']?.toString() ?? '',
                title: 'Note ${item['id'] ?? ''}',
                content: item['chatNote']?.toString() ?? '',
                timestamp: DateTime.fromMillisecondsSinceEpoch(
                  int.tryParse(item['timeStamp']?.toString() ?? '0') ?? 0,
                ),
                status: 'saved',
                agentName: item['agentId']?.toString(),
              );
            }).toList();
            // Sort by timestamp descending
            _notes.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          } catch (e) {
            debugPrint('⚠️ Error parsing notes: $e');
            _notes = [];
          }
        } else {
          _notes = [];
        }
      },
    );
  }

  Future<void> _saveNote(ChatNote existingNote, String newContent) async {
    setState(() => _isLoading = true);
    
    final userData = await HelperFunctions.getUserData();
    final agentId = userData?['agentId']?.toString() ?? userData?['id']?.toString() ?? 'unknown';
    
    // Create updated list
    List<Map<String, dynamic>> updatedNotesJson = _notes.map((n) {
      if (n.id == existingNote.id) {
        return {
          'id': n.id,
          'chatNote': newContent,
          'timeStamp': DateTime.now().millisecondsSinceEpoch,
          'agentId': agentId,
        };
      }
      return {
        'id': n.id,
        'chatNote': n.content,
        'timeStamp': n.timestamp.millisecondsSinceEpoch,
        'agentId': n.agentName ?? 'unknown',
      };
    }).toList();

    final result = await _chatRepository.updateChatNote(
      inboxId: widget.inboxId,
      chatNote: json.encode(updatedNotesJson),
    );

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${failure}')));
      },
      (success) {
        if (success) {
          _fetchNotes().then((_) => setState(() => _isLoading = false));
        } else {
          setState(() => _isLoading = false);
        }
      },
    );
  }

  Future<void> _addNewNote(String content) async {
    setState(() => _isLoading = true);

    final userData = await HelperFunctions.getUserData();
    final agentId =
        userData?['agentId']?.toString() ??
            userData?['id']?.toString() ??
            'unknown';

    int maxId = -1;

    for (var n in _notes) {
      final id = int.tryParse(n.id) ?? -1;
      if (id > maxId) maxId = id;
    }

    List<Map<String, Object>> updatedNotesJson =
    _notes.map((n) => {
      'id': n.id,
      'chatNote': n.content,
      'timeStamp': n.timestamp.millisecondsSinceEpoch,
      'agentId': n.agentName ?? 'unknown',
    }).toList();

    updatedNotesJson.add({
      'id': (maxId + 1).toString(),
      'chatNote': content,
      'timeStamp': DateTime.now().millisecondsSinceEpoch,
      'agentId': agentId,
    });

    final result = await _chatRepository.updateChatNote(
      inboxId: widget.inboxId,
      chatNote: json.encode(updatedNotesJson),
    );

    result.fold(
          (failure) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $failure')));
        setState(() => _isLoading = false);
      },
          (success) {
        if (success) {
          _fetchNotes().then((_) => setState(() => _isLoading = false));
        } else {
          setState(() => _isLoading = false);
        }
      },
    );
  }

  Future<void> _deleteNote(ChatNote note) async {
    setState(() => _isLoading = true);
    
    List<Map<String, dynamic>> updatedNotesJson = _notes
      .where((n) => n.id != note.id)
      .map((n) => {
        'id': n.id,
        'chatNote': n.content,
        'timeStamp': n.timestamp.millisecondsSinceEpoch,
        'agentId': n.agentName ?? 'unknown',
      }).toList();

    final result = await _chatRepository.updateChatNote(
      inboxId: widget.inboxId,
      chatNote: json.encode(updatedNotesJson),
    );

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${failure}')));
        setState(() => _isLoading = false);
      },
      (success) {
        if (success) {
          _fetchNotes().then((_) => setState(() => _isLoading = false));
        } else {
          setState(() => _isLoading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCFE),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            Expanded(
              child: _isLoading 
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF6B21A8)))
                : _notes.isEmpty 
                  ? _buildEmptyState()
                  : _buildNotesList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.note_alt_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No notes found for this chat',
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF6B21A8), size: 20),
          ),
          const SizedBox(width: 8),
          const Text(
            'Notes',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B21A8),
            ),
          ),
          IconButton(
            onPressed: _showAddNoteDialog,
            icon: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF6B21A8).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Color(0xFF6B21A8), size: 20),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
            ),
            child: const Icon(Icons.check_rounded, color: Color(0xFF10B981), size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search insights...',
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(Icons.search, color: Colors.grey[400], size: 20),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey[100]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey[100]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF6B21A8), width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildNotesList() {
    final filteredNotes = _notes.where((note) {
      if (_searchController.text.isEmpty) return true;
      return note.content.toLowerCase().contains(_searchController.text.toLowerCase());
    }).toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: filteredNotes.length,
      itemBuilder: (context, index) {
        return _buildNoteCard(filteredNotes[index]);
      },
    );
  }

  Widget _buildNoteCard(ChatNote note) {
    return GestureDetector(
      onTap: () => _showEditNoteDialog(note),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8B5CF6).withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: Colors.grey[50]!),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ),
                _buildNoteStatusIcon(note),
                if (note.tags.isNotEmpty)
                  Row(
                    children: note.tags.map((tag) => _buildTag(tag)).toList(),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              note.content,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                height: 1.5,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(Icons.access_time_rounded, size: 14, color: const Color(0xFF6B21A8).withOpacity(0.5)),
                const SizedBox(width: 8),
                Text(
                  DateFormat('dd MMM yyyy • hh:mm a').format(note.timestamp).toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[400],
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                if (note.status == 'draft')
                  Text(
                    'DRAFT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple[200],
                      letterSpacing: 0.5,
                    ),
                  )
                else if (note.status == 'saved')
                   Row(
                     children: [
                       const Icon(Icons.done_all_rounded, size: 14, color: Color(0xFF10B981)),
                       const SizedBox(width: 4),
                       Text(
                         'Saved',
                         style: TextStyle(
                           fontSize: 10,
                           fontWeight: FontWeight.bold,
                           color: const Color(0xFF10B981).withOpacity(0.8),
                         ),
                       ),
                     ],
                   ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteStatusIcon(ChatNote note) {
    if (note.status == 'critical') {
      return const Text('!', style: TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold, fontSize: 18));
    }
    if (note.status == 'saved' || note.id == '1') {
      return Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: Color(0xFF10B981),
          shape: BoxShape.circle,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildTag(String tag) {
    Color tagColor = tag == 'A' ? const Color(0xFF8B5CF6) : const Color(0xFF10B981);
    return Container(
      margin: const EdgeInsets.only(left: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: tagColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        tag,
        style: TextStyle(
          color: tagColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showAddNoteDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _EditNoteBottomSheet(
          note: ChatNote(id: '', title: '', content: '', timestamp: DateTime.now()), 
          agentName: _currentAgentName,
          isNew: true,
          onSave: (content) {
            _addNewNote(content);
          },
        );
      },
    );
  }

  void _showEditNoteDialog(ChatNote note) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _EditNoteBottomSheet(
          note: note, 
          agentName: _currentAgentName,
          onSave: (content) {
            _saveNote(note, content);
          },
          onDelete: () {
            _deleteNote(note);
          },
        );
      },
    );
  }
}

class _EditNoteBottomSheet extends StatefulWidget {
  final ChatNote note;
  final String agentName;
  final bool isNew;
  final Function(String) onSave;
  final VoidCallback? onDelete;

  const _EditNoteBottomSheet({
    required this.note, 
    required this.agentName, 
    this.isNew = false,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<_EditNoteBottomSheet> createState() => _EditNoteBottomSheetState();
}

class _EditNoteBottomSheetState extends State<_EditNoteBottomSheet> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.note.content);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF3F4F6),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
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
            'Note details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _controller,
                    maxLines: 8,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF4B5563), height: 1.6),
                    decoration: const InputDecoration(
                      hintText: 'Enter your note here...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (val) {
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Last modified by ${widget.agentName}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                      ),
                      const Spacer(),
                      Text(
                        '${_controller.text.length} / 1000',
                        style: TextStyle(
                          fontSize: 11, 
                          color: _controller.text.length > 1000 ? Colors.red : Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF6B21A8), Color(0xFF3B82F6)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6B21A8).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () {
                  if (_controller.text.trim().isNotEmpty) {
                    widget.onSave(_controller.text.trim());
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  widget.isNew ? 'Create Note' : 'Save Changes',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ),
          if (!widget.isNew && widget.onDelete != null)
            const SizedBox(height: 12),
          if (!widget.isNew && widget.onDelete != null)
            TextButton(
              onPressed: () {
                widget.onDelete!();
                Navigator.pop(context);
              },
              child: const Text(
                'Delete Note',
                style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w600),
              ),
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
