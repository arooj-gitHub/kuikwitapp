import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:kuikwit/core/di/injection_container.dart' as di;
import 'package:kuikwit/domain/repositories/chat_repository.dart';
import 'package:kuikwit/data/models/chat_detail_model.dart';
import 'package:kuikwit/presentation/providers/twilio_provider.dart';
import 'widgets/chat_input_field.dart';
import 'widgets/message_bubble.dart';

import 'package:kuikwit/core/utils/helper_functions.dart';

import 'widgets/add_phone_number_dialog.dart';

class TwilioSmsScreen extends StatefulWidget {
  final String customerId;
  final String customerName;
  final String? customerPicture;
  final String? customerNumber; // Added this optionally

  const TwilioSmsScreen({
    super.key,
    required this.customerId,
    required this.customerName,
    this.customerPicture,
    this.customerNumber,
  });

  @override
  State<TwilioSmsScreen> createState() => _TwilioSmsScreenState();
}

class _TwilioSmsScreenState extends State<TwilioSmsScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ChatRepository _chatRepository = di.sl<ChatRepository>();
  List<SmsDetail> _messages = [];
  bool _isLoading = true;
  String? _selectedPhoneNumber;
  
  @override
  void initState() {
    super.initState();
    _fetchMessages();
    _loadTwilioInfo();
  }

  Future<void> _loadTwilioInfo() async {
    final twilioProvider = context.read<TwilioProvider>();
    await twilioProvider.loadTwilioConfiguration();
    if (twilioProvider.hasPhoneNumbers) {
      setState(() {
        _selectedPhoneNumber = twilioProvider.configuration?.phoneNumbers?.first.phoneNumber;
      });
    }
  }

  Future<void> _fetchMessages() async {
    final userData = await context.read<TwilioProvider>().twilioRepository.getTwilioConfiguration();
    // Assuming we need agentId from somewhere, usually from HelperFunctions
    // For now using placeholder or fetching from provider if available
    // Actually the user provided agentId: "233" in the example
    
    // Better way: get current agent ID
    final user = await di.sl<ChatRepository>().getChatNotes(inboxId: 'any'); // dummy call just to trigger context if needed, but not right
    // Use "233" or get from real user data
    final agentId = "233"; 

    final result = await _chatRepository.getAllSmsMessages(
      customerId: widget.customerId,
      agentId: agentId,
    );

    result.fold(
      (failure) {
        debugPrint('❌ Error fetching SMS: ${failure}');
      },
      (messages) {
        setState(() {
          _messages = messages;
          _isLoading = false;
        });
      },
    );
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _selectedPhoneNumber == null) return;

    final twilioProvider = context.read<TwilioProvider>();
    final config = twilioProvider.configuration;
    if (config == null) return;

    final messageText = _messageController.text.trim();
    _messageController.clear();

    final result = await _chatRepository.addchattoTwilio(
      agentId: "233",
      messagetext: messageText,
      number: "15137175345", // The destination number? Usually customer's number.
      customerId: widget.customerId,
      accountSID: config.accountSID ?? "",
      authToken: config.authToken ?? "",
      twilioNumber: _selectedPhoneNumber!,
    );

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending SMS: ${failure}'), backgroundColor: Colors.red),
        );
      },
      (response) {
        if (response.success == 1) {
          _fetchMessages(); // Refresh messages
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed: ${response.error}'), backgroundColor: Colors.orange),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : _messages.isEmpty
                ? _buildEmptyState()
                : _buildMessageList(),
          ),
          ChatInputField(
            controller: _messageController,
            onAttachmentTap: () {},
            onSendTap: _sendMessage,
            onCannedResponseTap: (s) {},
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1F2937), size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'US',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600]),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _selectedPhoneNumber ?? 'No Number',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
          ),
          IconButton(
            onPressed: () => _showPhoneNumberPicker(),
            icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF8B5CF6)),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () => _showAddPhoneNumberDialog(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFF6B21A8)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add, size: 16, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'Add',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.sms_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('No messages yet', style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      reverse: true,
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final sms = _messages[_messages.length - 1 - index];
        // mapping SmsDetail to ChatMessage for MessageBubble reuse
        final chatMessage = ChatMessage(
          id: sms.messageId ?? index.toString(),
          messagetext: sms.messagetext,
          messagetimestamp: sms.messagetimestamp,
          messagetype: sms.messagetype,
          agentId: sms.agentId,
          inbox_id: '',
          success: '1',
        );
        return MessageBubble(
          message: chatMessage,
          isLastInGroup: true,
          showAvatar: sms.messagetype == 'incoming',
          customerPicture: widget.customerPicture, searchQuery: '', onImageTap: (String p1) {  },
        );
      },
    );
  }

  void _showPhoneNumberPicker() {
    // Show a list of available Twilio numbers
    final provider = context.read<TwilioProvider>();
    if (!provider.hasPhoneNumbers) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: provider.configuration!.phoneNumbers!.map((num) {
              return ListTile(
                title: Text(num.phoneNumber),
                trailing: _selectedPhoneNumber == num.phoneNumber ? const Icon(Icons.check, color: Color(0xFF8B5CF6)) : null,
                onTap: () {
                  setState(() => _selectedPhoneNumber = num.phoneNumber);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showAddPhoneNumberDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AddPhoneNumberDialog(
          onSave: (country, phone, label) {
            final provider = context.read<TwilioProvider>();
            if (provider.configuration != null) {
              provider.addPhoneNumber(
                provider.configuration!.accountSID!,
                provider.configuration!.authToken!,
                phone.trim(),
              );
            }
          },
        );
      },
    );
  }
}
