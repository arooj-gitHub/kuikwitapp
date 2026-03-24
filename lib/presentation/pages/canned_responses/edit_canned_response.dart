import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/canned_response.dart';
import '../../providers/canned_responses_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_widget.dart';

class EditCannedResponse extends StatefulWidget {
  final CannedResponse cannedResponse;

  const EditCannedResponse({
    super.key,
    required this.cannedResponse,
  });

  @override
  State<EditCannedResponse> createState() => _EditCannedResponseState();
}

class _EditCannedResponseState extends State<EditCannedResponse> {
  late TextEditingController _responseController;
  late TextEditingController _shortcutController;
  late String _type;
  String? _responseError;
  String? _shortcutError;

  @override
  void initState() {
    super.initState();
    _responseController = TextEditingController(text: widget.cannedResponse.long);
    _shortcutController = TextEditingController(text: widget.cannedResponse.short);
    _type = widget.cannedResponse.type;
  }

  @override
  void dispose() {
    _responseController.dispose();
    _shortcutController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    bool isValid = true;
    setState(() {
      _shortcutError = null;
      _responseError = null;
    });

    if (_shortcutController.text.trim().isEmpty) {
      setState(() => _shortcutError = 'Shortcut is required');
      isValid = false;
    } else if (_shortcutController.text.trim().length < 3) {
      setState(() => _shortcutError = 'Shortcut must be at least 3 characters');
      isValid = false;
    }

    if (_responseController.text.trim().isEmpty) {
      setState(() => _responseError = 'Response text is required');
      isValid = false;
    } else if (_responseController.text.trim().length < 6) {
      setState(() => _responseError = 'Response text must be at least 6 characters');
      isValid = false;
    }

    return isValid;
  }

  Future<void> _handleSave() async {
    if (!_validateForm()) return;

    final provider = context.read<CannedResponsesProvider>();
    final success = await provider.updateExistingCannedResponse(
      id: widget.cannedResponse.id,
      short: _shortcutController.text.trim(),
      long: _responseController.text.trim(),
      type: _type,
    );

    if (success && mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _handleDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Canned Response'),
        content: const Text('Are you sure you want to delete this canned response?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final provider = context.read<CannedResponsesProvider>();
      final success = await provider.deleteExistingCannedResponse(id: widget.cannedResponse.id);
      if (success && mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Edit Canned Response'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xff272525),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _handleDelete,
          ),
          TextButton(
            onPressed: _handleSave,
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Consumer<CannedResponsesProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const LoadingWidget();
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Update the text shortcut and response message. Shortcuts must be at least three characters.",
                  style: TextStyle(
                    color: Color(0xffA0A0A0),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  height: 150,
                  isNumeric: false,
                  onTap: () {},
                  bgColor: Colors.white,
                  controller: _responseController,
                  hintText: "Response text",
                  topHeading: "Response message",
                  borderWidth: 1,
                  isCommaRequired: false,
                  topHeadingFontWeight: FontWeight.w400,
                  topHeadingTextColor: const Color(0xff777777),
                  textFieldTextColor: Colors.black,
                  textFieldTextSize: 14,
                  textFieldFontWeight: FontWeight.w400,
                  showError: _responseError != null,
                  isReadOnly: false,
                  errorMessage: _responseError ?? "",
                  onChange: (v) {
                    if (_responseError != null && v.length >= 6) {
                      setState(() => _responseError = null);
                    }
                  },
                  isTextFieldActive: false,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  isNumeric: false,
                  onTap: () {},
                  bgColor: Colors.white,
                  controller: _shortcutController,
                  hintText: "Shortcut (e.g. /hello)",
                  topHeading: "Shortcut",
                  borderWidth: 1,
                  isCommaRequired: false,
                  topHeadingFontWeight: FontWeight.w400,
                  topHeadingTextColor: const Color(0xff777777),
                  textFieldTextColor: Colors.black,
                  textFieldTextSize: 14,
                  textFieldFontWeight: FontWeight.w400,
                  showError: _shortcutError != null,
                  isReadOnly: false,
                  errorMessage: _shortcutError ?? "",
                  onChange: (v) {
                    if (_shortcutError != null && v.length >= 3) {
                      setState(() => _shortcutError = null);
                    }
                  },
                  isTextFieldActive: false,
                ),
                const SizedBox(height: 24),
                // Type selection if needed
                DropdownButtonFormField<String>(
                  value: _type == 'generic' || _type == 'generic_response' ? 'generic_response' : 'my_response',
                  decoration: InputDecoration(
                    labelText: "Type",
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color(0xff777777), width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: "my_response",
                      child: Row(
                        children: [
                          Icon(Icons.person),
                          SizedBox(width: 8),
                          Text("My Response"),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: "generic_response",
                      child: Row(
                        children: [
                          Icon(Icons.group),
                          SizedBox(width: 8),
                          Text("Generic Response"),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _type = value == 'generic_response' ? 'generic' : 'personal';
                      });
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
