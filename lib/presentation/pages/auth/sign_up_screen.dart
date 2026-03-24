
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/presentation/pages/auth/widgets/user_verification_bottom_sheet.dart';
import 'package:kuikwit/presentation/widgets/custom_text_field.dart';
import 'sign_in_screen.dart';
import 'widgets/social_login_buttons.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  static const String registerMutation = """
  mutation Register(\$username: String!, \$password: String!, \$confirmedPassword: String!, \$email: String!) {
    register(username: \$username, password: \$password, confirmedPassword: \$confirmedPassword, email: \$email) {
      success
      error
      result
    }
  }
""";

  Future<void> registerUser(
      BuildContext context) async {
    final GraphQLClient client = GraphQLProvider.of(context).value;

    final MutationOptions options = MutationOptions(
      document: gql(registerMutation),
      variables: {
        'username': userNameController.text,
        'password': passwordController.text,
        'confirmedPassword': confirmPassController.text,
        'email': emailController.text,
      },
    );

    final QueryResult result = await client.mutate(options);

    if (result.hasException) {
      // Don't log sensitive error details in production
      return;
    }

    final data = result.data?['register'];
    if (data['success'] == 1 || data['success'] == true) {
      // Show verification bottom sheet after successful registration
      if (mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (BuildContext context) {
            return UserVerificationBottomSheet(
              email: emailController.text.trim(),

            );
          },
        );
      }
    }
   else if(data['error']!=""){
      Fluttertoast.showToast(
        msg:data['error'],
        toastLength: Toast.LENGTH_SHORT,  // or Toast.LENGTH_LONG
        gravity: ToastGravity.BOTTOM,     // Position: TOP, BOTTOM, CENTER
        timeInSecForIosWeb: 1,             // For iOS/Web
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 14.0,
      );
    }

  }
  bool enableEmail=false;
  bool enablePass=false;
  bool enableName=false;
  bool enableMobile=false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPassController = TextEditingController();
  final TextEditingController userNameController = TextEditingController();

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
              Color(0xFFFCF4FF),
              Color(0xFFF3E5FF),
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
                   SizedBox(height: screenHeight * 0.04),
                  Center(
                    child: _FloatingLogo(),
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  Center(child: _buildRichText("Create Account")),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      "Get started today by entering your details",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF6B6B6B),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  
                  // Name Field
                  _buildTextField(
                    controller: userNameController,
                    hintText: "Enter your name",
                    isActive: enableName,
                    onTap: () => setState(() {
                      enableName = true;
                      enableEmail = false;
                      enablePass = false;
                      enableMobile = false;
                    }),
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  // Email Field
                  _buildTextField(
                    controller: emailController,
                    hintText: "Enter your email",
                    isActive: enableEmail,
                    onTap: () => setState(() {
                      enableName = false;
                      enableEmail = true;
                      enablePass = false;
                      enableMobile = false;
                    }),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  
                  // Password Field
                  _buildPasswordField(
                    controller: passwordController,
                    hintText: "Create a password",
                    obscure: _obscurePassword,
                    isActive: enablePass,
                    onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
                    onTap: () => setState(() {
                      enableName = false;
                      enableEmail = false;
                      enablePass = true;
                      enableMobile = false;
                    }),
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  // Confirm Password Field
                  _buildPasswordField(
                    controller: confirmPassController,
                    hintText: "Confirm your password",
                    obscure: _obscureConfirmPassword,
                    isActive: enableMobile,
                    onToggle: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                    onTap: () => setState(() {
                      enableName = false;
                      enableEmail = false;
                      enablePass = false;
                      enableMobile = true;
                    }),
                  ),
                  
                  SizedBox(height: screenHeight * 0.04),
                  
                  // Sign Up Button
                  GestureDetector(
                    onTap: () => registerUser(context),
                    child: Container(
                      height: 55,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4D1277),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4D1277).withAlpha(80),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          )
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          "Sign Up",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(height: screenHeight * 0.04),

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
                  const SizedBox(height: 25),
                  const SocialLoginButtons(),

                  SizedBox(height: screenHeight * 0.04),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have an account? ",
                        style: TextStyle(color: Color(0xff838383), fontSize: 15),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const SignInScreen()),
                          );
                        },
                        child: const Text(
                          "Log In",
                          style: TextStyle(
                            color: Color(0xFF4D1277),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.04),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Container(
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
        controller: controller,
        onTap: onTap,
        style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Color(0xff838383), fontSize: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF4D1277), width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required bool obscure,
    required bool isActive,
    required VoidCallback onToggle,
    required VoidCallback onTap,
  }) {
    return Container(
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
        controller: controller,
        obscureText: obscure,
        onTap: onTap,
        style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Color(0xff838383), fontSize: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF4D1277), width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          suffixIcon: IconButton(
            icon: Icon(
              obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: const Color(0xff838383),
              size: 20,
            ),
            onPressed: onToggle,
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
              color: const Color(0xFF4D1277).withAlpha(20),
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
