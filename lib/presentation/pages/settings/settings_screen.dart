import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/helper_functions.dart';
import '../instagram/instagram_integration_screen.dart';
import '../twilio/twilio_integration_screen.dart';
import '../facebook/facebook_management_screen.dart';
import '../instagram/instagram_management_screen.dart';
import '../whatsapp/whatsapp_management_screen.dart';
import '../canned_responses/canned_responses_screen.dart';
import '../labels/labels_screen.dart';
import '../../widgets/layout/bottom_nav_bar.dart';
import '../profile/profile_screen.dart';
import '../subscription/buy_package_screen.dart';
import '../reports/report_screen.dart';
import '../subscription/billing_screen.dart';
import '../auth/sign_in_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _channelsExpanded = false;
  String? _userPicture;
  String? _userName;
  String? _userEmail;
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      setState(() {
        _userPicture = userData['picture']?.toString();
        _userName = userData['username']?.toString() ?? userData['name']?.toString();
        _userEmail = userData['email']?.toString() ?? userData['username']?.toString() ?? 'dev@pro';
        final designation = userData['designation'];
        if (designation is Map) {
          _userRole = designation['name']?.toString().toLowerCase();
        } else {
          _userRole = designation?.toString().toLowerCase();
        }
      });
    }
  }

  Future<void> _handleSignOut() async {
    // Unregister FCM token from backend so no more notifications are received for this account
    await NotificationService().unRegisterTokenOnServer();
    
    await HelperFunctions.clearUserData();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const SignInScreen()),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        bottomNavigationBar: CustomBottomNavBar(selectedIndex: 3),
        body: Column(
          children: [
            // Header Card
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.bolt,
                              color: Colors.green,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Settings',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.grey[200],
                            backgroundImage: _userPicture != null && _userPicture!.isNotEmpty
                                ? NetworkImage(_userPicture!)
                                : null,
                            child: _userPicture == null || _userPicture!.isEmpty
                                ? Text(
                                    _userName != null && _userName!.isNotEmpty
                                        ? _userName![0].toUpperCase()
                                        : 'U',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                 
                  // Search Bar

                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // INTEGRATIONS Section
                    if (_userRole != 'agent') ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'INTEGRATIONS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[500],
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      _buildIntegrationsSection(),
                      const SizedBox(height: 24),
                    ],

                    // SUPPORT Section
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'SUPPORT',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[500],
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    _buildGeneralMenuItem(
                      context,
                      icon: Icons.play_circle_fill,
                      iconColor: Colors.red,
                      title: 'App Setup Guide',
                      onTap: () => launchUrl(Uri.parse('https://www.youtube.com/watch?v=ELf2MlpUUNY')),
                    ),
                    const SizedBox(height: 24),

                    // GENERAL Section
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'GENERAL',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[500],
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    _buildGeneralMenuItem(
                      context,
                      icon: Icons.bolt,
                      iconColor: const Color(0xFFFF6B35), // Orange
                      title: 'Canned Responses',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CannedResponsesScreen()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildGeneralMenuItem(
                      context,
                      icon: Icons.label,
                      iconColor: const Color(0xFF1877F2), // Blue
                      title: 'Labels',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LabelsScreen()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildGeneralMenuItem(
                      context,
                      icon: Icons.person,
                      iconColor: const Color(0xFF64748B), // Dark grey
                      title: 'Profile',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ProfileScreen()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildGeneralMenuItem(
                      context,
                      icon: Icons.assessment,
                      iconColor: const Color(0xFF8B5CF6), // Purple
                      title: 'Reports',
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ReportScreen()),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // SUBSCRIPTION Section
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'SUBSCRIPTION',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[500],
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    _buildGeneralMenuItem(
                      context,
                      icon: Icons.description,
                      iconColor: const Color(0xFF10B981), // Green
                      title: 'Billing',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const BillingScreen()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildGeneralMenuItem(
                      context,
                      icon: Icons.diamond,
                      iconColor: const Color(0xFF4D1277), // Purple
                      title: 'Upgrade Plan',
                      badge: 'PRO',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const BuyPackageScreen()),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Sign Out Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Center(
                        child: TextButton.icon(
                          onPressed: _handleSignOut,
                          icon: const Icon(
                            Icons.logout,
                            color: Colors.red,
                            size: 18,
                          ),
                          label: const Text(
                            'Sign Out',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntegrationsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                setState(() {
                  _channelsExpanded = !_channelsExpanded;
                });
              },
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4D1277).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.star,
                        color: Color(0xFF4D1277),
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Channels',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _channelsExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: const Color(0xFF64748B),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_channelsExpanded) ...[
            const Divider(height: 1, color: Color(0xFFE5E9F0)),
            _buildChannelItem(
              context,
              icon: Icons.facebook,
              iconColor: const Color(0xFF1877F2),
              title: 'Facebook',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FacebookManagementScreen()),
              ),
            ),
           _buildChannelItem(
              context,
              icon: Icons.camera_alt,
              iconColor: const Color(0xFFE4405F),
              title: 'Instagram',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const InstagramManagementScreen()),
              ),
            ),
            _buildChannelItem(
              context,
              icon: Icons.chat_bubble,
              iconColor: const Color(0xFF25D366),
              title: 'Whatsapp',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WhatsAppManagementScreen()),
              ),
            ),
            _buildChannelItem(
              context,
              icon: Icons.phone,
              iconColor: Colors.purple.shade300,
              title: 'Twilio',

              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TwilioIntegrationScreen()),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChannelItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    String? badge,
    Color? badgeColor,
    Color? badgeTextColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: Color(0xFFE5E9F0), width: 1),
            ),
          ),
          child: Row(
            children: [
          /*    Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),*/
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),
              if (badge != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor ?? Colors.purple.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: badgeTextColor ?? const Color(0xFF4D1277),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF64748B),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralMenuItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    String? badge,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                        fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                if (badge != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4D1277),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:  Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF64748B),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
