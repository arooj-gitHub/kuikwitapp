import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/presentation/widgets/custom_text_field.dart';
import '../dashboard/dashboard_screen.dart';
import 'forget_pass_screen.dart';
import 'sign_up_screen.dart';
import '../subscription/buy_package_screen.dart';
import '../../../core/utils/helper_functions.dart';
import '../../../core/constants/app_colors.dart';
import 'widgets/user_verification_bottom_sheet.dart';
import '../../../core/services/notification_service.dart';
import 'widgets/social_login_buttons.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  @override
  void initState() {
    super.initState();
    // Do not clear user data automatically, as it breaks session preservation
  }

  bool enableEmail = false;
  bool enablePass = false;
  bool isLoading = false;
  bool _obscurePassword = true;
  final String loginMutation = """
    mutation Login(\$email: String!, \$password: String!) {
      login(email: \$email, password: \$password) {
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
        stripe_id
        subscriptionId
        stripe_subscription_status
        message
      }
    }
  """;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Widget _buildRichText(String main) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: const TextStyle(
          fontSize: 26,
          color: Color(0xFF1E1E1E),
          height: 1.2,
          fontFamily: 'Roboto',
        ),
        children: [
          TextSpan(
            text: main,
            style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final horizontalPadding = screenWidth > 600 ? 40.0 : 28.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        height: screenHeight,
        width: screenWidth,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFFBF8FF), // Lighter shady color
              Color(0xFFFAF5FF), // More subtle purple tint
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: screenHeight * 0.05),
                  Center(
                    child: _FloatingLogo(),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Center(child: _buildRichText("Hey, welcome Back")),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      "Enter your credentials to access your account",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF6B6B6B),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.05),
                  
                  // Email Field
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(5),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: CustomTextField(
                      isNumeric: false,
                      onTap: () {
                        setState(() {
                          enableEmail = true;
                          enablePass = false;
                        });
                      },
                      bgColor: Colors.white,
                      controller: emailController,
                      hintText: "Enter your email",
                      topHeading: "",
                      borderWidth: 0,
                      isCommaRequired: false,
                      topHeadingTextColor: Colors.transparent,
                      textFieldTextColor: Colors.black,
                      textFieldTextSize: 15,
                      textFieldFontWeight: FontWeight.w500,
                      showError: false,
                      isReadOnly: false,
                      onChange: (String value) {},
                      isTextFieldActive: enableEmail,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.025),
                  
                  // Password Field
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(5),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: TextField(
                      controller: passwordController,
                      obscureText: _obscurePassword,
                      onTap: () {
                        setState(() {
                          enableEmail = false;
                          enablePass = true;
                        });
                      },
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: "Enter your password",
                        hintStyle: const TextStyle(
                          color: Color(0xff838383),
                          fontSize: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppColors.primaryPurple, width: 1.5),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: const Color(0xff838383),
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ForgetPassScreen()),
                        );
                      },
                      child: const Text(
                        "Forgot Password?",
                        style: TextStyle(
                          color: AppColors.primaryPurple,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  
                  // Login Button
                  Mutation(
                    options: MutationOptions(
                      document: gql(loginMutation),
                      onCompleted: (dynamic resultData) async {
                        setState(() {
                          isLoading = false;
                        });
                        if (resultData != null) {
                          Fluttertoast.showToast(
                            msg: "User Login successfully",
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.BOTTOM,
                            backgroundColor: const Color(0xff01C25F),
                            textColor: Colors.white,
                            fontSize: 16.0,
                          );
                          await HelperFunctions.saveUserData(resultData['login']);
                          
                          // Register FCM token for the new logged-in account
                          NotificationService().registerTokenOnServer();
                          
                          if (mounted) {
                            final userData = await HelperFunctions.getUserData();
                            final bool hasIssue = userData != null ? await HelperFunctions.hasSubscriptionIssue(userData) : false;
                            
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
                      },
                      onError: (error) {
                        setState(() {
                          isLoading = false;
                        });
                        
                        final graphqlErrors = error?.graphqlErrors;
                        if (graphqlErrors != null && graphqlErrors.isNotEmpty) {
                          final firstError = graphqlErrors.first;
                          final errorExtensions = firstError.extensions;
                          
                          // Check for userVerification error type in extensions
                          bool isVerificationError = false;
                          if (errorExtensions != null) {
                            final errorType = errorExtensions['type'];
                            if (errorType == 'userVerification') {
                              isVerificationError = true;
                            }
                          }
                          
                          final errorMessage = firstError.message;
                          if (!isVerificationError && 
                              (errorMessage.toLowerCase().contains('not verified') ||
                               errorMessage.toLowerCase().contains('verification'))) {
                            isVerificationError = true;
                          }
                          
                          if (isVerificationError) {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => UserVerificationBottomSheet(
                                email: emailController.text,
                              ),
                            );
                            return;
                          }
                          
                          Fluttertoast.showToast(msg: errorMessage);
                        }
                      },
                    ),
                    builder: (RunMutation runMutation, QueryResult? result) {
                      return GestureDetector(
                        onTap: () {
                          if (emailController.text.isEmpty || passwordController.text.isEmpty) {
                            Fluttertoast.showToast(msg: "Please enter all fields");
                            return;
                          }
                          setState(() {
                            isLoading = true;
                          });
                          runMutation({
                            'email': emailController.text,
                            'password': passwordController.text,
                          });
                        },
                        child: Container(
                          height: 55,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.primaryPurple,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryPurple.withAlpha(80),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              )
                            ],
                          ),
                          child: Center(
                            child: isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text(
                                    "Log In",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
                  
                  SizedBox(height: screenHeight * 0.04),
                  
                  // Divider
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.withOpacity(0.3))),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text("or", style: TextStyle(color: Color(0xff838383))),
                      ),
                      Expanded(child: Divider(color: Colors.grey.withOpacity(0.3))),
                    ],
                  ),
                  
                  SizedBox(height: screenHeight * 0.03),
                  
                  // Social Login Buttons
                  const SocialLoginButtons(),

                  SizedBox(height: screenHeight * 0.04),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(color: Color(0xff838383), fontSize: 15),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const SignUpScreen()),
                          );
                        },
                        child: const Text(
                          "Register Now",
                          style: TextStyle(
                            color: AppColors.primaryPurple,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.05),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingLogo extends StatefulWidget {
  @override
  State<_FloatingLogo> createState() => _FloatingLogoState();
}

class _FloatingLogoState extends State<_FloatingLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 8 * Curves.easeInOut.transform(_controller.value)),
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryPurple.withAlpha(20),
              blurRadius: 15,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: Image.asset(
          "assets/images/app_logo.png",
          height: 70,
          width: 70,
        ),
      ),
    );
  }
}
