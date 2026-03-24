import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../providers/social_auth_provider.dart';
import '../../dashboard/dashboard_screen.dart';

class SocialLoginButtons extends StatelessWidget {
  final double? buttonSize;
  final double? iconSize;
  final double spacing;

  const SocialLoginButtons({
    super.key,
    this.buttonSize,
    this.iconSize,
    this.spacing = 15,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isDesktop = screenWidth > 1024;

    final socialButtonSize = buttonSize ?? (isDesktop ? 80.0 : (isTablet ? 75.0 : 70.0));
    final socialIconSize = iconSize ?? (isDesktop ? 26.0 : (isTablet ? 24.0 : 22.0));

    return Consumer<SocialAuthProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSocialButton(
                  context,
                  iconPath: "assets/images/google.png",
                  size: socialButtonSize,
                  iconSize: socialIconSize,
                  onTap: () => _handleLogin(context, () => provider.loginWithGoogle()),
                ),
                SizedBox(width: spacing),
                _buildSocialButton(
                  context,
                  iconPath: "assets/images/fb.png",
                  size: socialButtonSize,
                  iconSize: socialIconSize,
                  onTap: () => _handleLogin(context, () => provider.loginWithFacebook()),
                ),
                SizedBox(width: spacing),
                _buildSocialButton(
                  context,
                  iconPath: "assets/images/inst.png",
                  size: socialButtonSize,
                  iconSize: socialIconSize,
                  onTap: () => _handleLogin(context, () => provider.loginWithInstagram()),
                ),
              ],
            ),
            if (provider.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  provider.error!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _handleLogin(BuildContext context, Future<bool> Function() loginTask) async {
    final success = await loginTask();
    if (success) {
      if (context.mounted) {
        Fluttertoast.showToast(
          msg: "Login Successful",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: const Color(0xff01C25F),
          textColor: Colors.white,
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
      }
    }
  }

  Widget _buildSocialButton(
    BuildContext context, {
    required String iconPath,
    required double size,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(width: 1, color: const Color(0xffE8E8E8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Image.asset(
            iconPath,
            height: iconSize,
            width: iconSize,
          ),
        ),
      ),
    );
  }
}
