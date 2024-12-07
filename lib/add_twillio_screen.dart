
import 'package:flutter/material.dart';
import 'package:kuikwit/custom_text_field.dart';

class TwilioTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Row(
          children: [
            Image.asset("assets/images/set.png",height:45,width:45),const SizedBox(width:10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Twilio to Kuikwit',
                  style: TextStyle(
                      color:Color(0xff272525),
                      fontSize: 16,
                      fontWeight: FontWeight.w500),
                ),
                Text(
                  'Provide Account SID and Auth token\nto connect your Twilio account',
                  style: TextStyle(
                      color:Color(0xff838383),
                      fontSize: 14,
                      fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        CustomTextField(
          isNumeric: false,
          onTap: () {
          },
          bgColor: Colors.white,
          controller: TextEditingController(),
          hintText: "",
          topHeading: "Account SID",
          borderWidth: 1,
          isCommaRequired: false,
          topHeadingFontWeight: FontWeight.w400,
          topHeadingTextColor:const Color(0xff777777),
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
        CustomTextField(
          isNumeric: false,
          onTap: () {
          },
          bgColor: Colors.white,
          controller: TextEditingController(),
          hintText: "",
          topHeading: "Auth Token",
          borderWidth: 1,
          isCommaRequired: false,
          topHeadingFontWeight: FontWeight.w400,
          topHeadingTextColor:const Color(0xff777777),
          textFieldTextColor: Colors.black,
          textFieldTextSize: 14,
          textFieldFontWeight: FontWeight.w400,
          showError: false,
          isReadOnly: false,
          errorMessage: "",
          onChange: (String value) {},
          isTextFieldActive: false,
        ),
        const SizedBox(height: 16),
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
                "Authorize App",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
     /*   const Divider(height: 32),
        const Text('Connected to Twilio', style: TextStyle(fontWeight: FontWeight.bold)),
        SwitchListTile(
          title: const Text('+123-456-7890'),
          value: true,
          onChanged: (bool value) {},
        ),
        SwitchListTile(
          title: const Text('+152-820-9512'),
          value: true,
          onChanged: (bool value) {},
        ),
        SwitchListTile(
          title: const Text('+102-938-9250'),
          value: false,
          onChanged: (bool value) {},
        ),
        ListTile(
          leading: const Icon(Icons.add),
          title: const Text('Add Twilio Phone Number'),
          onTap: () {},
        ),*/
      ],
    );
  }
}