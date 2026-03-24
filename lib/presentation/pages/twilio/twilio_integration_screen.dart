import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../providers/twilio_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/premium_loading_overlay.dart';

class TwilioIntegrationScreen extends StatefulWidget {
  const TwilioIntegrationScreen({super.key});

  @override
  _TwilioIntegrationScreenState createState() => _TwilioIntegrationScreenState();
}

class _TwilioIntegrationScreenState extends State<TwilioIntegrationScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _accountSIDController = TextEditingController();
  final TextEditingController _authTokenController = TextEditingController();
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TwilioProvider>().loadTwilioConfiguration();
    });
  }

  @override
  void dispose() {
    _accountSIDController.dispose();
    _authTokenController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Consumer<TwilioProvider>(
        builder: (context, provider, child) {
          final isConnected = provider.isConfigured;

          return Stack(
            children: [
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // --- Premium Sliver App Bar ---
                  SliverAppBar(
                    expandedHeight: isConnected ? 220 : 180,
                    pinned: true,
                    stretch: true,
                    backgroundColor: const Color(0xFFF22F46), // Twilio Red
                    elevation: 0,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                      onPressed: () => Navigator.pop(context),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      stretchModes: const [StretchMode.zoomBackground],
                      centerTitle: true,
                      titlePadding: const EdgeInsets.only(bottom: 25, left: 40, right: 40),
                      title: Text(
                        'Twilio | Messages',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                      background: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                                colors: [Color(0xFFF22F46), Color(0xFF191E2B)],
                              ),
                            ),
                          ),
                          // Decorative elements
                          Positioned(
                            top: -30,
                            right: -10,
                            child: CircleAvatar(
                              radius: 80,
                              backgroundColor: Colors.white.withOpacity(0.03),
                            ),
                          ),
                          Positioned(
                            top: 60,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.message_rounded, size: 30, color: Color(0xFFF22F46)),
                                ),
                                if (isConnected) ...[
                                  const SizedBox(height: 8),
                                  _buildSmallActionBtn(
                                    label: 'Disconnect Account',
                                    onTap: () => _showDisconnectDialog(context, provider),
                                    isOutlined: true,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          // Curved bottom
                          Positioned(
                            bottom: -1,
                            child: Container(
                              height: 20,
                              width: MediaQuery.of(context).size.width,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF8F9FA),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(30),
                                  topRight: Radius.circular(30),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // --- Main Content Section ---
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        children: [
                          if (isConnected)
                            _buildConnectedState(provider)
                          else
                            _buildNotConnectedState(provider),
                          const SizedBox(height: 50),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              PremiumLoadingOverlay(
                isVisible: provider.isLoading,
                message: "Syncing Twilio...",
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSmallActionBtn({required String label, required VoidCallback onTap, required bool isOutlined}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isOutlined ? Colors.transparent : Colors.white24,
          borderRadius: BorderRadius.circular(20),
          border: isOutlined ? Border.all(color: Colors.white, width: 1) : null,
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildNotConnectedState(TwilioProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAnimatedItem(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Connect Twilio',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1A1A1A)),
              ),
              const SizedBox(height: 6),
              Text(
                'Provide your Account SID and Auth Token to enable programmable messaging.',
                style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildAnimatedItem(index: 2, child: _buildConfigurationForm(provider)),
      ],
    );
  }

  Widget _buildConfigurationForm(TwilioProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildFieldLabel("ACCOUNT SID"),
          CustomTextField(
            isNumeric: false,
            onTap: () {},
            bgColor: const Color(0xFFF8F9FA),
            controller: _accountSIDController,
            hintText: "ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
            topHeading: "",
            borderWidth: 0,
            isCommaRequired: false,
            textFieldTextColor: Colors.black,
            textFieldTextSize: 14,
            showError: false,
            onChange: (String value) {}, isTextFieldActive: false,
          ),
          const SizedBox(height: 20),
          _buildFieldLabel("AUTH TOKEN"),
          CustomTextField(
            isNumeric: false,
            onTap: () {},
            bgColor: const Color(0xFFF8F9FA),
            controller: _authTokenController,
            hintText: "Enter Token",
            topHeading: "",
            borderWidth: 0,
            isCommaRequired: false,
            textFieldTextColor: Colors.black,
            textFieldTextSize: 14,
            showError: false,
            onChange: (String value) {}, isTextFieldActive: false,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: provider.isLoading ? null : () {
                if (_accountSIDController.text.isEmpty || _authTokenController.text.isEmpty) {
                  provider.showToast('Please fill in all fields', isError: true);
                  return;
                }
                provider.addConfiguration(
                  _accountSIDController.text.trim(),
                  _authTokenController.text.trim(),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF22F46),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: Text(
                provider.isLoading ? "AUTHORIZING..." : "AUTHORIZE APP",
                style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 1),
        ),
      ),
    );
  }

  Widget _buildConnectedState(TwilioProvider provider) {
    final config = provider.configuration!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAnimatedItem(
          index: 1,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'CONNECTED PHONE NUMBERS',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 1.5),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Live', style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Phone Numbers Section
        if (config.phoneNumbers.isNotEmpty) ...[
          ...List.generate(config.phoneNumbers.length, (index) {
            return _buildAnimatedItem(
              index: index + 2,
              child: _buildPhoneNumberCard(config.phoneNumbers[index], provider),
            );
          }),
        ],
        
        // Disconnect Account Button at the bottom
        const SizedBox(height: 32),
        _buildAnimatedItem(
          index: config.phoneNumbers.length + 2,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: OutlinedButton.icon(
              onPressed: () => _showDisconnectDialog(context, provider),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('DISCONNECT TWILIO ACCOUNT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFF22F46),
                side: const BorderSide(color: Color(0xFFF22F46), width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneNumberCard(phoneNumber, TwilioProvider provider) {
    final config = provider.configuration!;
    final isActive = phoneNumber.active;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF22F46).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.phone_iphone_rounded, color: Color(0xFFF22F46), size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      phoneNumber.phoneNumber,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isActive ? 'CONNECTED' : 'DISCONNECTED',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isActive ? Colors.green : Colors.grey,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: provider.isLoading ? null : () {
                if (isActive) {
                  provider.disconnectPhoneNumber(
                    config.accountSID!,
                    config.authToken!,
                    phoneNumber.phoneNumber,
                  );
                } else {
                  provider.connectPhoneNumber(
                    config.accountSID!,
                    config.authToken!,
                    phoneNumber.phoneNumber,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive ? const Color(0xFFFEE2E2) : const Color(0xFFEFF6FF),
                foregroundColor: isActive ? const Color(0xFFB91C1C) : const Color(0xFF1D4ED8),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: Text(
                isActive ? 'DISCONNECT' : 'CONNECT',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }



  void _showDisconnectDialog(BuildContext context, TwilioProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Disconnect Twilio'),
          content: const Text('Are you sure you want to disconnect your Twilio account?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _accountSIDController.clear();
                _authTokenController.clear();
                provider.disconnectConfiguration();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Disconnect'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedItem({required int index, required Widget child}) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, _) {
        final start = 0.1 + (index * 0.05);
        final end = start + 0.5;
        final opacity = CurvedAnimation(
          parent: _animationController,
          curve: Interval(start.clamp(0.0, 1.0), end.clamp(0.0, 1.0), curve: Curves.easeOut),
        ).value;
        final slide = CurvedAnimation(
          parent: _animationController,
          curve: Interval(start.clamp(0.0, 1.0), end.clamp(0.0, 1.0), curve: Curves.easeOutBack),
        ).value;

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - slide)),
            child: child,
          ),
        );
      },
    );
  }
}
