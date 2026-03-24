import 'package:flutter/material.dart';

class PersonalInfoSection extends StatelessWidget {
  final bool editMode;
  final TextEditingController nameController;
  final TextEditingController pseudonymController;
  final TextEditingController phoneController;
  final String email;

  const PersonalInfoSection({
    super.key,
    required this.editMode,
    required this.nameController,
    required this.pseudonymController,
    required this.phoneController,
    required this.email,
  });

  Widget _field(String label, TextEditingController controller, {bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            enabled: enabled,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              filled: true,
              fillColor: enabled ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF4D1277), width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _field("Full Name", nameController, enabled: editMode),
        _field("Pseudonym", pseudonymController, enabled: editMode),
        _field("Phone", phoneController, enabled: editMode),
        _field("Email Address", TextEditingController(text: email), enabled: false),
      ],
    );
  }
}
