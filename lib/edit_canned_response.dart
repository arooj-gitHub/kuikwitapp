
import 'package:flutter/material.dart';
import 'package:kuikwit/custom_text_field.dart';

class EditCannedResponse extends StatefulWidget {
  const EditCannedResponse({super.key,required this.responseController, required this.shortcutController});
  final String responseController;
  final String shortcutController;

  @override
  State<EditCannedResponse> createState() => _EditCannedResponseState();
}

class _EditCannedResponseState extends State<EditCannedResponse> {
  final TextEditingController responseController = TextEditingController();
  final TextEditingController shortcutController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState

    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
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
                      Text(
                        "Edit this Canned Response",
                        style: const TextStyle(
                          color: Color(0xff272525),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "Save",
                    style: const TextStyle(
                      color: Color(0xff272525),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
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
                  Text(
                    "Add a text shortcut to quickly insert this reply.Shortcuts must be at least three characters.",
                    style: TextStyle(
                        color: Color(0xffA0A0A0),
                        fontSize: 14,
                        fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height:16),
                  CustomTextField(
                    height: 150,
                    isNumeric: false,
                    onTap: (){
                    },
                    bgColor: Colors.white,
                    controller: responseController,
                    hintText: widget.responseController,
                    topHeading: "Responses text",
                    borderWidth: 1,
                    isCommaRequired: false,
                    topHeadingFontWeight: FontWeight.w400,
                    topHeadingTextColor:Color(0xff777777),
                    textFieldTextColor: Colors.black,
                    textFieldTextSize: 14,
                    textFieldFontWeight: FontWeight.w400,
                    showError: false,
                    isReadOnly: false,
                    errorMessage: "",
                    onChange: (String value) {}, isTextFieldActive: false,
                  ),
                  SizedBox(height: 16),
                  CustomTextField(
                    isNumeric: false,
                    onTap: (){
                    },
                    bgColor: Colors.white,
                    controller: shortcutController,
                    hintText: widget.shortcutController,
                    topHeading: "Shortcut",
                    borderWidth: 1,
                    isCommaRequired: false,
                    topHeadingFontWeight: FontWeight.w400,
                    topHeadingTextColor:Color(0xff777777),
                    textFieldTextColor: Colors.black,
                    textFieldTextSize: 14,
                    textFieldFontWeight: FontWeight.w400,
                    showError: false,
                    isReadOnly: false,
                    errorMessage: "",
                    onChange: (String value) {}, isTextFieldActive: false,
                  ),
                ],),
            )
          ],
        ),

      ),
    );
  }
}
