import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/custom_text_field.dart';
import 'package:kuikwit/repositories/settings_repository.dart';

class CreateCannedResponseScreen extends StatefulWidget {
  const CreateCannedResponseScreen({super.key});

  @override
  State<CreateCannedResponseScreen> createState() =>
      _CreateCannedResponseScreenState();
}

class _CreateCannedResponseScreenState
    extends State<CreateCannedResponseScreen> {
  final TextEditingController responseController = TextEditingController();
  final TextEditingController shortcutController = TextEditingController();
  String type="generic";

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Mutation(
          options: MutationOptions(
            document: gql(SettingRepository.addUserCannedResponseMutation),
            onCompleted: (dynamic resultData) {
              if (resultData != null && resultData['addUserCannedResponse']['success']) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Canned Response added successfully!")),
                );
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      resultData?['addUserCannedResponse']['error'] ?? "An error occurred.",
                    ),
                  ),
                );
              }
            },
            onError: (error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(error.toString())),
              );
            },
          ),
          builder: (RunMutation runMutation, QueryResult? result) {
            return Column(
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
                            onTap: () {
                              Navigator.pop(context);
                            },
                          ),
                          const SizedBox(
                              width: 8), // Add spacing between the icon and title
                          const Text(
                            "Create Canned Response",
                            style: TextStyle(
                              color: Color(0xff272525),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          if (responseController.text.isNotEmpty &&
                              shortcutController.text.length >= 3) {
                            runMutation({
                              'mainSuperAdminId': 1, // Replace with actual ID
                              'agentId': 2,          // Replace with actual ID
                              'type': type,        // Replace with actual type
                              'short': shortcutController.text,
                              'long': responseController.text,
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please fill all fields correctly."),
                              ),
                            );
                          }
                        },
                        child: const Text(
                          "Save",
                          style: TextStyle(
                            color: Color(0xff272525),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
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
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: "Type",
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color:Color(0xff777777),width:1),
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: "my_response",
                            child: Row(
                              children: [
                                Icon(Icons.person, color: Colors.purple),
                                SizedBox(width: 8),
                                Text("My Response"),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: "generic_response",
                            child: Row(
                              children: [
                                Icon(Icons.group, color: Colors.purple),
                                SizedBox(width: 8),
                                Text("Generic Response"),
                              ],
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          if(value=="Generic Response"){
                            type="generic";
                          }
                          setState(() {

                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        height: 150,
                        isNumeric: false,
                        onTap: () {},
                        bgColor: Colors.white,
                        controller: responseController,
                        hintText: "Canned responses message",
                        topHeading: "Responses text",
                        borderWidth: 1,
                        isCommaRequired: false,
                        topHeadingFontWeight: FontWeight.w400,
                        topHeadingTextColor: const Color(0xff777777),
                        textFieldTextColor: Colors.black,
                        textFieldTextSize: 14,
                        textFieldFontWeight: FontWeight.w400,
                        showError: false,
                        isReadOnly: false,
                        errorMessage: "",
                        onChange: (String value) {}, isTextFieldActive: false,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        isNumeric: false,
                        onTap: () {},
                        bgColor: Colors.white,
                        controller: shortcutController,
                        hintText: "Add Shortcut",
                        topHeading: "Shortcut",
                        borderWidth: 1,
                        isCommaRequired: false,
                        topHeadingFontWeight: FontWeight.w400,
                        topHeadingTextColor: const Color(0xff777777),
                        textFieldTextColor: Colors.black,
                        textFieldTextSize: 14,
                        textFieldFontWeight: FontWeight.w400,
                        showError: false,
                        isReadOnly: false,
                        errorMessage: "",
                        onChange: (String value) {}, isTextFieldActive: false,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
