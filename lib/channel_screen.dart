

import 'package:flutter/material.dart';
import 'package:kuikwit/add_twillio_screen.dart';
import 'package:kuikwit/custom_text_field.dart';

import 'facebook_integration_screen.dart';

class ChannelsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("Channels"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Website"),
              Tab(text: "Chat page"),
              Tab(text: "Facebook"),
              Tab(text: "Twilio"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            WebsiteTab(),
            const Center(child: Text("Chat page setup")),
            FacebookIntegration(),
            TwilioTab(),
          ],
        ),
      ),
    );
  }
}

class WebsiteTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Install kuikwit",
            style: TextStyle(
                color:Color(0xff272525),
                fontSize: 16,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          const Text(
              "To see kuikwit on your website, you'll need to add a bit of code or configure an integration.", style: TextStyle(
              color:Color(0xff838383),
              fontSize: 14,
              fontWeight: FontWeight.w500),),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.code),
            label: const Text("Install kuikwit code manually"),
          ),
          const SizedBox(height: 20),
          CustomTextField(
            isNumeric: false,
            onTap: () {
            },
            bgColor: Colors.white,
            controller: TextEditingController(),
            hintText: "Your Suggestions",
            topHeading: "",
            borderWidth: 1,
            isCommaRequired: false,
            topHeadingFontWeight: FontWeight.w400,
            topHeadingTextColor: Colors.transparent,
            textFieldTextColor: Colors.black,
            textFieldTextSize: 14,
            textFieldFontWeight: FontWeight.w400,
            showError: false,
            isReadOnly: false,
            errorMessage: "",
            onChange: (String value) {},
            isTextFieldActive: false,
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ).copyWith(
              backgroundColor: MaterialStateProperty.resolveWith<Color>(
                    (states) => Colors.transparent,
              ),
              elevation: MaterialStateProperty.all(0), // Remove button shadow
            ),
            child: Ink(
              decoration: BoxDecoration(
                color: const Color(0xff4D1277),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Container(
                alignment: Alignment.center,
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width,
                  minHeight: 52,
                ),
                child: const Text(
                  "Submit",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}