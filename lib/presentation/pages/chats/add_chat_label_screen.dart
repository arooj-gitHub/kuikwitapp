import 'package:flutter/material.dart';
class ChatLabelScreen extends StatefulWidget {
  const ChatLabelScreen({super.key});

  @override
  State<ChatLabelScreen> createState() => _ChatLabelScreenState();
}

class _ChatLabelScreenState extends State<ChatLabelScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
       backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                height: 56, // Standard app bar height
                decoration: const BoxDecoration(
                  color: Colors.white, // Background color
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12, // Subtle shadow for separation
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          child: const Icon(
                            Icons.arrow_back,
                            color: Color(0xff272525),
                            size: 20,
                          ),
                          onTap: (){
                            Navigator.pop(context);
                          },
                        ),
                        const SizedBox(width: 8), // Add spacing between the icon and title
                        const Text(
                          "Details",
                          style: TextStyle(
                            color: Color(0xff272525),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Image.asset("assets/images/search.png",height: 24,width:24)
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.purple,
                            width: 2,
                          ),
                        ),
                      ),
                      child: const Text(
                        'General info',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      alignment: Alignment.center,
                      child: const Text(
                        'Add form',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Profile Information
              const Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage('assets/profile.jpg'), // Replace with actual image
                  ),
                  SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Andrew Jones',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Facebook',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        'Page name: Test Page',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Send Message Section
              const Text(
                'Send messages',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                ),
                child: const Text('Send'),
              ),
              const SizedBox(height: 24),

              // Set Reminder Section
              const Text(
                'Set reminder',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const TextField(
                decoration: InputDecoration(
                  hintText: 'Select date and time',
                  suffixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // Chat Notes Section
              const Text(
                'Chat notes',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const TextField(
                decoration: InputDecoration(
                  hintText: 'Save chat notes here',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                  ),
                  child: const Text('Save'),
                ),
              ),
              const SizedBox(height: 16),

              // Chat Notes Tags Section
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    label: Text('New customer'),
                    backgroundColor: Colors.greenAccent,
                  ),
                  Chip(
                    label: Text('Important'),
                    backgroundColor: Colors.redAccent,
                  ),
                  Chip(
                    label: Text('Spectrum'),
                    backgroundColor: Colors.blueAccent,
                  ),
                  Chip(
                    label: Text('PP Drop'),
                    backgroundColor: Colors.orangeAccent,
                  ),
                  Chip(
                    label: Text('ONC'),
                    backgroundColor: Colors.yellowAccent,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

