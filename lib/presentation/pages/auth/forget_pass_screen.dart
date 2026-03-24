import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/presentation/widgets/custom_text_field.dart';
import 'widgets/verification_bottom_sheet.dart';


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
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;
    final isDesktop = screenWidth > 1024;
    
    // Responsive values
    final logoSize = isDesktop ? 150.0 : (isTablet ? 140.0 : 125.0);
    final titleFontSize = isDesktop ? 30.0 : (isTablet ? 28.0 : 26.0);
    final horizontalPadding = isDesktop ? 32.0 : (isTablet ? 24.0 : 16.0);
    final maxContentWidth = isDesktop ? 500.0 : double.infinity;
    
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxContentWidth),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                child: Column(
                  children: [
                    SizedBox(height: screenHeight * 0.02),
                    Image.asset("assets/images/app_logo.png", height: logoSize, width: logoSize),
                    SizedBox(height: screenHeight * 0.03),
                    Text(
                      "Forgot Password?",
                      style: TextStyle(
                        color: const Color(0xff272525),
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      "No worries, we'll send you reset instructions",
                      style: TextStyle(
                        color: Color(0xff838383),
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: screenHeight * 0.03),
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
                          setState(() => isLoading = false);
                          if (resultData != null && (resultData['requestresettoken']['success']==1)) {
                            Fluttertoast.showToast(
                              msg:resultData['requestresettoken']['error'] ?? 'Code sent successfully',
                              toastLength: Toast.LENGTH_SHORT,  // or Toast.LENGTH_LONG
                              gravity: ToastGravity.BOTTOM,     // Position: TOP, BOTTOM, CENTER
                              timeInSecForIosWeb: 1,             // For iOS/Web
                              backgroundColor:  const Color(0xff01C25F),
                              textColor: Colors.white,
                              fontSize: 16.0,
                            );
                            // Show verification bottom sheet instead of navigating
                            if (mounted) {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (BuildContext context) {
                                  return VerificationBottomSheet(
                                    email: emailController.text.trim(),
                                    isSignUp: false,
                                  );
                                },
                              );
                            }
                          } else {
                            const error =  'An error occurred while sending email';
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(error)));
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
                            backgroundColor: WidgetStateProperty.resolveWith<Color>(
                                  (states) => Colors.transparent,
                            ),
                            elevation: WidgetStateProperty.all(0), // Remove button shadow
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
                    SizedBox(height: screenHeight * 0.05),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
