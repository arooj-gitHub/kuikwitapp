import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/auth_screens/sign_in_screen.dart';
import 'package:kuikwit/custom_text_field.dart';
import 'dart:math';

class ResetPassScreen extends StatefulWidget {
  const ResetPassScreen({super.key, required this.email});
  final String email;

  @override
  State<ResetPassScreen> createState() => _ResetPassScreenState();
}

class _ResetPassScreenState extends State<ResetPassScreen> {
  bool enableEmail = false;
  bool enablePass = false;

  // Controller for the password and confirm password fields
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  static const String _characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  static String generateToken(int length) {
    final Random random = Random();
    return List.generate(length, (index) => _characters[random.nextInt(_characters.length)]).join();
  }

  // The mutation for changing the password
  final String changePasswordMutation = """
    mutation changepasswordfromvalidresettoken(
      \$email: String!,
      \$token: String!,
      \$password: String!,
      \$resetpassword: String!
    ) {
      changepasswordfromvalidresettoken(
        email: \$email,
        token: \$token,
        password: \$password,
        resetpassword: \$resetpassword
      ) {
        success
        error
        result
      }
    }
  """;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            children: [
              Image.asset("assets/images/app_logo.png", height: 125, width: 125),
              const SizedBox(height: 15),
              const Text(
                "Set new password", // First part of the text
                style: TextStyle(
                  color: Color(0xff272525),
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                "Set the new password for your account:", // First part of the text
                style: TextStyle(
                  color: Color(0xff838383),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              Container(
                alignment: Alignment.center,
                child: Text(
                  widget.email, // Display email
                  style: const TextStyle(
                    color: Color(0xff272525),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 15),
              CustomTextField(
                isNumeric: false,
                onTap: () {
                  setState(() {
                    enableEmail = !enableEmail;
                    enablePass = false;
                  });
                },
                bgColor: Colors.white,
                controller: passwordController,
                hintText: "Password",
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
                isTextFieldActive: enableEmail,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                isNumeric: false,
                onTap: () {
                  setState(() {
                    enableEmail = false;
                    enablePass = !enablePass;
                  });
                },
                bgColor: Colors.white,
                controller: confirmPasswordController,
                hintText: "Confirm Password",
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
                isTextFieldActive: enablePass,
              ),
              const SizedBox(height: 15),
              Mutation(
                options: MutationOptions(
                  document: gql(changePasswordMutation),
                  onCompleted: (dynamic resultData) {
                    print("data from reset pass");
                    print(resultData['changepasswordfromvalidresettoken']);
                    if (resultData != null &&
                        (resultData['changepasswordfromvalidresettoken']['success']==1)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Password reset successfully!')),
                      );
                      // Navigate to Sign In screen
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const SignInScreen()),
                      );
                    } else {
                      final error =
                          resultData['changepasswordfromvalidresettoken']['error'] ??
                              'An error occurred';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error)),
                      );
                    }
                  },
                  onError: (error) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error?.graphqlErrors.first.message ?? 'An error occurred')),
                    );
                  },
                ),
                builder: (RunMutation runMutation, QueryResult? result) {
                  return ElevatedButton(
                    onPressed: () {
                      final email = widget.email;
                      final password = passwordController.text;
                      final confirmPassword = confirmPasswordController.text;

                      if (password == confirmPassword) {
                        // Call the mutation to reset the password
                        runMutation({
                          'email': email,
                          'token': generateToken(40), // Pass the reset token here
                          'password': password,
                          'resetpassword': confirmPassword,
                        });
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Passwords do not match')),
                        );
                      }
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
                          "Reset password",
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
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
