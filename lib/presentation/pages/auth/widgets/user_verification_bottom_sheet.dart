import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/utils/helper_functions.dart';
import '../../dashboard/dashboard_screen.dart';
import '../../subscription/buy_package_screen.dart';

class UserVerificationBottomSheet extends StatefulWidget {
  final String email;

  const UserVerificationBottomSheet({
    super.key,
    required this.email,
  });

  @override
  State<UserVerificationBottomSheet> createState() => _UserVerificationBottomSheetState();
}

class _UserVerificationBottomSheetState extends State<UserVerificationBottomSheet> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _countdown = 60; // 1 minute in seconds
  Timer? _countdownTimer;
  bool _isResendDisabled = true;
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
        plans
        hasTrial
        endDate
        stripe_subscription_status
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
      if (index < 5) {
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
    if (code.length != 6) return;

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
            msg: 'Account verified successfully!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: const Color(0xff01C25F),
            textColor: Colors.white,
            fontSize: 16.0,
          );
          Navigator.pop(context); // Close bottom sheet
          
          // Check for subscription issues before navigating
          final bool hasIssue = await HelperFunctions.hasSubscriptionIssue(data);
          
          if (mounted) {
            if (hasIssue) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const BuyPackageScreen()),
              );
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const DashboardScreen()),
              );
            }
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

  void _resendVerification(RunMutation runMutation) {
    if (_isResendDisabled) return;
    
    runMutation({'email': widget.email});
    setState(() {
      _isResendDisabled = true;
      _countdown = 60; // Reset to 1 minute
    });
    _countdownTimer?.cancel();
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller){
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
                      'Verify Your Email',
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
                      'We\'ve sent a verification code to your email address. Please enter the 6-digit code below.',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF838383),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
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
                  children: List.generate(6, (index) {
                    return SizedBox(
                      width: 50,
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
                      backgroundColor: const Color(0xFF4D1277),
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
                      'VERIFY',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Resend verification button
              Mutation(
                options: MutationOptions(
                  document: gql(resendCodeMutation),
                  onCompleted: (dynamic resultData) {
                    if (resultData != null && resultData['resendCode']['success'] == 1) {
                      Fluttertoast.showToast(
                        msg: resultData['resendCode']['error'] ?? 'Verification email resent successfully',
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
                      Fluttertoast.showToast(
                        msg: error?.graphqlErrors.first.message ?? 'Error resending verification email',
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.BOTTOM,
                        backgroundColor: Colors.red,
                        textColor: Colors.white,
                        fontSize: 16.0,
                      );
                    }
                  },
                ),
                builder: (RunMutation runMutation, QueryResult? result) {
                  return TextButton(
                    onPressed: _isResendDisabled ? null : () => _resendVerification(runMutation),
                    child: Text(
                      _isResendDisabled
                          ? 'Resend code (${_formatTime(_countdown)})'
                          : 'Resend verification email',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _isResendDisabled
                            ? Colors.grey
                            : const Color(0xFF4D1277),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
            ],
          ),
        );
      },
    );
  }
}
