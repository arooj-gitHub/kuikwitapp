

import 'package:flutter/material.dart';
import 'package:kuikwit/chats/widgets/edit_chat_notes_dialog.dart';

class ChatNotesScreen extends StatelessWidget {
  const ChatNotesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat notes'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildNoteItem(context, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.', '30 April 2023 02:39 am'),
          _buildNoteItem(context, 'consectetur adipiscing elit.', '28 April 2023 03:20 am'),
          _buildNoteItem(
            context,
            'Magna nisl nunc tincidunt enim porta pellentesque enim, Euismod scelerisque mollis cras',
            'Last edited by Agent 05 on 26 April 2023 12:36 am',
            editable: true,
          ),
          _buildNoteItem(context, 'Null accumsan nisl sed ultricies commodo. Ut fer mentum orci.', '20 April 2023 10:26 am'),
          _buildNoteItem(context, 'Magna nisl nunc tincidunt enim porta', '18 April 2023 03:39 am'),
        ],
      ),
    );
  }

  Widget _buildNoteItem(BuildContext context, String text, String timestamp, {bool editable = false}) {
    return GestureDetector(
      onTap: editable
          ? () {
        showDialog(
          context: context,
          builder: (context) => EditNoteDialog(noteText: text, timestamp: timestamp),
        );
      }
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: const TextStyle(fontSize: 16.0),
            ),
            const SizedBox(height: 4.0),
            Text(
              timestamp,
              style: const TextStyle(color: Colors.grey, fontSize: 12.0),
            ),
            const Divider(),
          ],
        ),
      ),
    );
  }
}