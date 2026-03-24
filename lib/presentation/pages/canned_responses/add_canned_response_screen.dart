import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/helper_functions.dart';
import '../../providers/canned_responses_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_text_field.dart';

class AddCannedResponseScreen extends StatefulWidget {
  const AddCannedResponseScreen({super.key});

  @override
  State<AddCannedResponseScreen> createState() => _AddCannedResponseScreenState();
}

class _AddCannedResponseScreenState extends State<AddCannedResponseScreen> {
  final TextEditingController _responseController = TextEditingController();
  final TextEditingController _shortcutController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _type = 'personal'; // Default to 'personal' for my_response
  int? _mainSuperAdminId;
  String? _agentId;
  bool _isLoading = false;

  // Validation errors
  String? _shortcutError;
  String? _responseError;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {

      setState(() {
        _mainSuperAdminId = int.parse(userData['mainSuperAdminId']);
        _agentId = userData['id']?.toString();
      });
    }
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

    // Validate shortcut (minimum 3 characters)
    if (_shortcutController.text.trim().isEmpty) {
      setState(() {
        _shortcutError = 'Shortcut is required';
      });
      isValid = false;
    } else if (_shortcutController.text.trim().length < 3) {
      setState(() {
        _shortcutError = 'Shortcut must be at least 3 characters';
      });
      isValid = false;
    }

    // Validate response text (minimum 6 characters)
    if (_responseController.text.trim().isEmpty) {
      setState(() {
        _responseError = 'Response text is required';
      });
      isValid = false;
    } else if (_responseController.text.trim().length < 6) {
      setState(() {
        _responseError = 'Response text must be at least 6 characters';
      });
      isValid = false;
    }

    return isValid;
  }

  Future<void> _saveCannedResponse() async {
    if (!_validateForm()) {
      return;
    }

    if (_mainSuperAdminId == null || _agentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load user data. Please login again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final provider = context.read<CannedResponsesProvider>();
    final success = await provider.addNewCannedResponse(
      mainSuperAdminId: _mainSuperAdminId!,
      agentId: _agentId!,
      type: _type,
      short: _shortcutController.text.trim(),
      long: _responseController.text.trim(),
    );

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      Navigator.pop(context, true); // Return true to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            CustomAppBar(
              title: 'Create Canned Response',
              onBackPressed: () => Navigator.pop(context),
              rightWidget: GestureDetector(
                onTap: _isLoading ? null : _saveCannedResponse,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xff4D1277)),
                        ),
                      )
                    : const Text(
                        "Save",
                        style: TextStyle(
                          color: Color(0xff272525),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
            ),
          // Content
          Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Add a text shortcut to quickly insert this reply. Shortcuts must be at least three characters.",
                        style: TextStyle(
                          color: Color(0xffA0A0A0),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Response Text Field
                      CustomTextField(
                        height: 150,
                        isNumeric: false,
                        onTap: () {},
                        bgColor: Colors.white,
                        controller: _responseController,
                        hintText: "Canned responses message",
                        topHeading: "Responses text",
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
                        onChange: (String value) {
                          if (_responseError != null && value.trim().length >= 6) {
                            setState(() {
                              _responseError = null;
                            });
                          }
                        },
                        isTextFieldActive: false,
                      ),
                      if (_responseError != null) ...[
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            _responseError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      // Shortcut Text Field
                      CustomTextField(
                        isNumeric: false,
                        onTap: () {},
                        bgColor: Colors.white,
                        controller: _shortcutController,
                        hintText: "Add Shortcut",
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
                        onChange: (String value) {
                          if (_shortcutError != null && value.trim().length >= 3) {
                            setState(() {
                              _shortcutError = null;
                            });
                          }
                        },
                        isTextFieldActive: false,
                      ),
                      if (_shortcutError != null) ...[
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            _shortcutError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      // Type Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: _type == 'generic' ? 'generic_response' : 'my_response',
                        decoration: InputDecoration(
                          labelText: "Type",
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(
                            borderSide: const BorderSide(color: Color(0xff777777), width: 1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: Color(0xff777777), width: 1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: Color(0xff4D1277), width: 1),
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
                          setState(() {
                            // Map dropdown values to API expected values
                            if (value == "generic_response") {
                              _type = "generic"; // API expects "generic"
                            } else {
                              _type = "personal"; // API expects "personal" for my_response
                            }
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
