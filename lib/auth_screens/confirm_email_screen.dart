import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/auth_screens/reset_pass_screen.dart';

class ConfirmEmailScreen extends StatefulWidget {
  const ConfirmEmailScreen({super.key, required this.email});
  final String email;

  @override
  State<ConfirmEmailScreen> createState() => _ConfirmEmailScreenState();
}

class _ConfirmEmailScreenState extends State<ConfirmEmailScreen> {
  final String resendCodeMutation = """
    mutation resendCode(\$email: String!) {
      resendCode(email: \$email) {
        success
        error
        result
      }
    }
  """;

  bool isButtonDisabled = false;
  int countdown = 60;
  Timer? countdownTimer;

  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }

  void startCountdown() {
    setState(() {
      isButtonDisabled = true;
    });
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown > 0) {
        setState(() {
          countdown--;
        });
      } else {
        countdownTimer?.cancel();
        setState(() {
          isButtonDisabled = false;
          countdown = 60;
        });
      }
    });
  }

  void resendCode(RunMutation runMutation) {
    final email = widget.email;
    runMutation({'email': email});
    startCountdown(); // Start the countdown when button is pressed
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
              Image.asset("assets/images/app_logo.png",
                  height: 125, width: 125),
              const SizedBox(height: 15),
              const Text(
                "Check Your email",
                style: TextStyle(
                  color: Color(0xff272525),
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                "We sent a password reset link to:",
                style: TextStyle(
                  color: Color(0xff838383),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                widget.email,
                style: const TextStyle(
                  color: Color(0xff272525),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed:(){
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ResetPassScreen(email: widget.email,)),
                  );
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
                  elevation: MaterialStateProperty.all(0),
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
                            "Click to reset",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Didn’t receive the email?",
                    style: TextStyle(
                      color: Color(0xff838383),
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(width: 8),
                  Mutation(
                      options: MutationOptions(
                        document: gql(resendCodeMutation),
                        onCompleted: (dynamic resultData) {
                          print("called on null");
                          print(resultData['requestresettoken']);
                          if (resultData != null &&
                              (resultData['requestresettoken']['success'] ==
                                  1)) {
                            Fluttertoast.showToast(
                              msg: resultData['requestresettoken']['error'],
                              toastLength:
                                  Toast.LENGTH_SHORT, // or Toast.LENGTH_LONG
                              gravity: ToastGravity
                                  .BOTTOM, // Position: TOP, BOTTOM, CENTER
                              timeInSecForIosWeb: 1, // For iOS/Web
                              backgroundColor: Color(0xff01C25F),
                              textColor: Colors.white,
                              fontSize: 16.0,
                            );
                            setState(() {
                              countdown=0;
                            });

                          } else {
                            final error = resultData['requestresettoken']
                                    ['error'] ??
                                'An error occurred';
                            ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(content: Text(error)));
                          }
                        },
                        onError: (error) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    error?.graphqlErrors.first.message ??
                                        'An error occurred')),
                          );
                        },
                      ),
                      builder: (RunMutation runMutation, QueryResult? result) {
                        return GestureDetector(
                          onTap: isButtonDisabled ? null : () => resendCode(runMutation),
                          child: isButtonDisabled
                              ? Text(
                            '00:$countdown',
                            style: const TextStyle(
                              color: const Color(0xff4D1277),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                              : const Text(
                            "Resend Code",
                            style: TextStyle(
                              color:  const Color(0xff4D1277),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        );
                      })
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
