

import 'package:flutter/material.dart';

class EditNoteDialog extends StatelessWidget {
  final String noteText;
  final String timestamp;

  const EditNoteDialog({Key? key, required this.noteText, required this.timestamp}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    TextEditingController controller = TextEditingController(text: noteText);

    return AlertDialog(
      title: const Text('Edit notes'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            maxLength: 1000,
            maxLines: 4,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            timestamp,
            style: const TextStyle(color: Colors.grey, fontSize: 12.0),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Delete', style: TextStyle(color: Colors.red)),
        ),
        ElevatedButton(
          onPressed: () {
            // Handle save
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
