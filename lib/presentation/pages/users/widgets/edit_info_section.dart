import 'package:flutter/material.dart';

class EditInfoSection extends StatelessWidget {
  final bool isEditMode;
  final TextEditingController chatLimitController;
  final TextEditingController commentLimitController;
  final String selectedStatus;
  final List<String> statuses;
  final ValueChanged<bool> onEditModeChanged;
  final ValueChanged<String?> onStatusChanged;

  const EditInfoSection({
    super.key,
    required this.isEditMode,
    required this.chatLimitController,
    required this.commentLimitController,
    required this.selectedStatus,
    required this.statuses,
    required this.onEditModeChanged,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
                value: isEditMode,
                onChanged: onEditModeChanged,
                activeThumbColor: const Color(0xFF4D1277),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _LimitField(
            label: 'Chat limit',
            hint: 'Concurrent chats',
            controller: chatLimitController,
            enabled: isEditMode,
          ),
          const SizedBox(height: 20),
          _LimitField(
            label: 'Comment limit',
            hint: 'Concurrent comments',
            controller: commentLimitController,
            enabled: isEditMode,
          ),
          const SizedBox(height: 20),
          _StatusDropdown(
            selectedStatus: selectedStatus,
            statuses: statuses,
            isEditMode: isEditMode,
            onChanged: onStatusChanged,
          ),
        ],
      ),
    );
  }
}

class _LimitField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool enabled;

  const _LimitField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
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
            fillColor: enabled ? Colors.white : const Color(0xFFF5F7FA),
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          hint,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

class _StatusDropdown extends StatelessWidget {
  final String selectedStatus;
  final List<String> statuses;
  final bool isEditMode;
  final ValueChanged<String?> onChanged;

  const _StatusDropdown({
    required this.selectedStatus,
    required this.statuses,
    required this.isEditMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
          initialValue: selectedStatus,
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
            fillColor: isEditMode ? Colors.white : const Color(0xFFF5F7FA),
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          items: statuses.map((status) {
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
          onChanged: isEditMode ? onChanged : null,
        ),
      ],
    );
  }
}
