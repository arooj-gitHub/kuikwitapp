import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'confirm_email_screen.dart';
import '../custom_text_field.dart';

class ForgetPassScreen extends StatefulWidget {
  const ForgetPassScreen({super.key});

  @override
  State<ForgetPassScreen> createState() => _ForgetPassScreenState();
}

class _ForgetPassScreenState extends State<ForgetPassScreen> {
  final TextEditingController emailController = TextEditingController();
  bool enableEmail = false;
  bool isLoading = false;

  final String resetTokenMutation = """
    mutation requestResetToken(\$email: String!) {
      requestresettoken(email: \$email) {
        success
        error
        result
      }
    }
  """;

  void sendResetInstructions(RunMutation runMutation) {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address')),
      );
      return;
    }

    setState(() => isLoading = true);

    runMutation({'email': email});
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 15),
              Image.asset("assets/images/app_logo.png", height: 125, width: 125),
              const SizedBox(height: 15),
              const Text(
                "Forgot Password?",
                style: TextStyle(
                  color: Color(0xff272525),
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 5),
              const Text(
                "No worries, we’ll send you reset instructions",
                style: TextStyle(
                  color: Color(0xff838383),
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                isNumeric: false,
                onTap: () {
                  setState(() {
                    enableEmail = !enableEmail;
                  });
                },
                bgColor: Colors.white,
                controller: emailController,
                hintText: "Email",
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
                isTextFieldActive: true,
              ),
              const SizedBox(height: 15),
              Mutation(
                options: MutationOptions(
                  document: gql(resetTokenMutation),
                  onCompleted: (dynamic resultData) {
                    print("erooooooooo");
                    print(resultData);
                    setState(() => isLoading = false);
                    if (resultData != null && (resultData['requestresettoken']['success']==1)) {
                      Fluttertoast.showToast(
                        msg:resultData['requestresettoken']['error'],
                        toastLength: Toast.LENGTH_SHORT,  // or Toast.LENGTH_LONG
                        gravity: ToastGravity.BOTTOM,     // Position: TOP, BOTTOM, CENTER
                        timeInSecForIosWeb: 1,             // For iOS/Web
                        backgroundColor:  Color(0xff01C25F),
                        textColor: Colors.white,
                        fontSize: 16.0,
                      );
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) =>  ConfirmEmailScreen(email: emailController.text,)),
                      );
                    } else {
                      const error =  'An error occurred while sending email';
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text(error)));
                    }
                  },
                  onError: (error) {
                    setState(() => isLoading = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error?.graphqlErrors.first.message ?? 'An error occurred while sending email')),
                    );
                  },
                ),
                builder: (RunMutation runMutation, QueryResult? result) {
                  return ElevatedButton(
                    onPressed: isLoading ? null : () => sendResetInstructions(runMutation),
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
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                          "Send instructions",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
