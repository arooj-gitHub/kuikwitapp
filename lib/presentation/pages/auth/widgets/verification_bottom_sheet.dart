import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/utils/helper_functions.dart';
import '../reset_pass_screen.dart';
import '../../subscription/buy_package_screen.dart';

class VerificationBottomSheet extends StatefulWidget {
  final String email;
  final String? randomCode; // Optional, for sign up flow
  final bool isSignUp; // true for sign up, false for forgot password

  const VerificationBottomSheet({
    super.key,
    required this.email,
    this.randomCode,
    this.isSignUp = false,
  });

  @override
  State<VerificationBottomSheet> createState() => _VerificationBottomSheetState();
}

class _VerificationBottomSheetState extends State<VerificationBottomSheet> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  int _countdown = 299; // 4:59 in seconds
  Timer? _countdownTimer;
  bool _isResendDisabled = false;
  bool _isVerifying = false;

  static const String verifyCodeMutation = """
    mutation VerifyCode(\$email: String!, \$randomCode: String!) {
      verifyCode(email: \$email, randomCode: \$randomCode) {
        id
        username
        pseudonym
        name
        status
        accessToken
        refreshToken
        designation {
          id
          name
          paneltype
        }
        managerId
        email
        number
        picture
        settings
        labels
        pagesData
        pages
        switchaccountsettings
        onlineStatus
        isUserLoggedIn
        mainSuperAdminId
        message
      }
    }
  """;

  static const String resendCodeMutation = """
    mutation resendCode(\$email: String!) {
      resendCode(email: \$email) {
        success
        error
        result
      }
    }
  """;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    // Auto-focus first field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        timer.cancel();
        setState(() {
          _isResendDisabled = false;
        });
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  void _onCodeChanged(int index, String value) {
    if (value.length == 1) {
      _controllers[index].text = value;
      if (index < 3) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
        _verifyCode();
      }
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyCode() async {
    final code = _controllers.map((c) => c.text).join();
    if (code.length != 4) return;

    setState(() {
      _isVerifying = true;
    });

    try {
      final GraphQLClient client = GraphQLProvider.of(context).value;
      final MutationOptions options = MutationOptions(
        document: gql(verifyCodeMutation),
        variables: {
          'email': widget.email,
          'randomCode': code,
        },
      );

      final QueryResult result = await client.mutate(options);

      if (result.hasException) {
        if (mounted) {
          Fluttertoast.showToast(
            msg: result.exception?.graphqlErrors.first.message ?? 'Verification failed',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.red,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
        setState(() {
          _isVerifying = false;
        });
        return;
      }

      final data = result.data?['verifyCode'];
      if (data != null) {
        await HelperFunctions.saveUserData(data);
        if (mounted) {
          Fluttertoast.showToast(
            msg: widget.isSignUp ? 'Account verified successfully!' : 'Code verified successfully!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: const Color(0xff01C25F),
            textColor: Colors.white,
            fontSize: 16.0,
          );
          Navigator.pop(context); // Close bottom sheet
          
          if (widget.isSignUp) {
            // Navigate to subscription screen after sign up verification
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const BuyPackageScreen()),
            );
          } else {
            // Navigate to reset password screen
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ResetPassScreen(email: widget.email)),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: 'Error: ${e.toString()}',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  void _resendCode(RunMutation runMutation) {
    if (_isResendDisabled) return;
    
    runMutation({'email': widget.email});
    setState(() {
      _isResendDisabled = true;
      _countdown = 299;
    });
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title with timer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Enter 4 digits code',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF272525),
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Color(0xFF838383)),
                    const SizedBox(width: 4),
                    Text(
                      _formatTime(_countdown),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF838383),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Instruction text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const Text(
                  'Enter code that we have sent to your email',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF838383),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.email,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF272525),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Code input fields
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(4, (index) {
                return SizedBox(
                  width: 60,
                  height: 60,
                  child: TextField(
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF272525),
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF4D1277), width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    onChanged: (value) => _onCodeChanged(index, value),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 32),
          // Continue button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isVerifying ? null : _verifyCode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4D1277), // Purple button
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  disabledBackgroundColor: const Color(0xFF4D1277).withOpacity(0.6),
                ),
                child: _isVerifying
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'CONTINUE',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Resend code
          Mutation(
            options: MutationOptions(
              document: gql(resendCodeMutation),
              onCompleted: (dynamic resultData) {
                if (resultData != null && resultData['resendCode']['success'] == 1) {
                  Fluttertoast.showToast(
                    msg: resultData['resendCode']['error'] ?? 'Code resent successfully',
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: const Color(0xff01C25F),
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                }
              },
              onError: (error) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(error?.graphqlErrors.first.message ?? 'Error resending code'),
                    ),
                  );
                }
              },
            ),
            builder: (RunMutation runMutation, QueryResult? result) {
              return TextButton(
                onPressed: _isResendDisabled ? null : () => _resendCode(runMutation),
                child: Text(
                  'Resend code',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _isResendDisabled
                        ? Colors.grey
                        : const Color(0xff01C25F),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }
}
