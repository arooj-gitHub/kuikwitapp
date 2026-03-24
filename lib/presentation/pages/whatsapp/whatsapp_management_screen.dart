import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/whatsapp_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../../core/utils/helper_functions.dart';
import '../../widgets/social_integration_dialogs.dart';
import '../../widgets/premium_loading_overlay.dart';

class WhatsAppManagementScreen extends StatefulWidget {
  const WhatsAppManagementScreen({super.key});

  @override
  State<WhatsAppManagementScreen> createState() => _WhatsAppManagementScreenState();
}

class _WhatsAppManagementScreenState extends State<WhatsAppManagementScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _animationController.forward();
    _loadUserAndData();
  }

  Future<void> _loadUserAndData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null && userData['mainSuperAdminId'] != null) {
      setState(() {
        _userId = int.tryParse(userData['mainSuperAdminId'].toString());
      });
      if (_userId != null && mounted) {
        context.read<WhatsAppProvider>().fetchPages(_userId!);
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Consumer<WhatsAppProvider>(
        builder: (context, provider, child) {
          return Stack(
            children: [
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // --- Premium Sliver App Bar ---
                  SliverAppBar(
                    expandedHeight: (provider.facebookUserProfile != null || provider.pages.isNotEmpty) ? 260 : 180,
                    pinned: true,
                    stretch: true,
                    backgroundColor: const Color(0xFF25D366),
                    elevation: 0,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                      onPressed: () => Navigator.pop(context),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      stretchModes: const [StretchMode.zoomBackground],
                      centerTitle: true,
                      titlePadding: const EdgeInsets.only(bottom: 30, left: 40, right: 40),
                      title: Text(
                        'WhatsApp | Messenger',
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
                                colors: [Color(0xFF25D366), Color(0xFF075E54)],
                              ),
                            ),
                          ),
                          // Decorative elements
                          Positioned(
                            bottom: -10,
                            right: -10,
                            child: CircleAvatar(
                              radius: 70,
                              backgroundColor: Colors.white.withOpacity(0.05),
                            ),
                          ),
                          Positioned(
                            top: 60,
                            child: _buildHeaderContent(provider),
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
                          if (provider.pages.isEmpty && !provider.isLoading)
                            _buildAnimatedItem(index: 1, child: _buildEmptyState(provider))
                          else if (provider.pages.isNotEmpty)
                            _buildConnectedList(provider.pages, provider),
                          const SizedBox(height: 50),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              PremiumLoadingOverlay(
                isVisible: provider.isLoading,
                message: "Updating WhatsApp status...",
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderContent(WhatsAppProvider provider) {
    final profile = provider.facebookUserProfile;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (profile != null) ...[
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: CircleAvatar(
              radius: 35,
              backgroundImage: NetworkImage(profile['picture']['data']['url']),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            profile['name'] ?? 'WhatsApp User',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSmallActionBtn(
                label: 'Logout',
                onTap: () => SocialIntegrationDialogs.showLogoutDialog(
                  context: context,
                  platform: IntegrationPlatform.whatsapp,
                  onConfirm: () => provider.logoutFacebook(),
                ),
                isOutlined: true,
              ),
              const SizedBox(width: 12),
              _buildSmallActionBtn(
                label: 'Add Channel',
                onTap: () => _userId != null ? provider.launchWhatsAppSignup(context, _userId!) : null,
                isOutlined: false,
              ),
            ],
          )
        ] else ...[
            SizedBox(height: 50, child: Image.asset("assets/images/whatsapp_logo.png")),
          const SizedBox(height: 12),
          const Text(
            'Connect WhatsApp Business',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ],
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

  Widget _buildEmptyState(WhatsAppProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF25D366).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset("assets/images/whatsapp_logo.png"),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Channels Connected',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1A1A1A)),
          ),
          const SizedBox(height: 8),
          Text(
            'Connect your phone number using the Meta Embedded Signup flow to start managing messages.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.4),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: (provider.isLoading || _userId == null) ? null : () => provider.launchWhatsAppSignup(context, _userId!),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: Text(
                provider.isLoading ? 'CONNECTING...' : 'CONNECT WITH FACEBOOK',
                style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedList(List pages, WhatsAppProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text(
            'CONNECTED CHANNELS',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 1.5),
          ),
        ),
        const SizedBox(height: 8),
        ...List.generate(pages.length, (index) {
          return _buildAnimatedItem(
            index: index + 1,
            child: _buildChannelCard(pages[index], provider),
          );
        }),
      ],
    );
  }

  Widget _buildChannelCard(dynamic page, WhatsAppProvider provider) {
    final initial = page.name.isNotEmpty ? page.name[0].toUpperCase() : '?';
    final isConnected = (page.isSelected == true);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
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
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF25D366).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: page.picture != null 
                    ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(page.picture!))
                    : Text(initial, style: const TextStyle(color: Color(0xFF25D366), fontSize: 24, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      page.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isConnected ? Colors.green : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isConnected ? 'Active' : 'Disconnected',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isConnected ? Colors.green : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => SocialIntegrationDialogs.showDeleteDialog(
                  context: context,
                  itemName: page.name,
                  platform: IntegrationPlatform.whatsapp,
                  onConfirm: () => provider.deletePage(page.pageId),
                ),
                icon: const Icon(Icons.delete_sweep_outlined, color: Color(0xFFE53935), size: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (isConnected) {
                  SocialIntegrationDialogs.showDisconnectDialog(
                    context: context,
                    itemName: page.name,
                    platform: IntegrationPlatform.whatsapp,
                    onConfirm: () => provider.disconnectPage(page.pageId),
                  );
                } else {
                  SocialIntegrationDialogs.showConnectDialog(
                    context: context,
                    itemName: page.name,
                    platform: IntegrationPlatform.whatsapp,
                    onConfirm: () => provider.connectPage(page.pageId),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isConnected ? const Color(0xFFFEE2E2) : const Color(0xFFEFF6FF),
                foregroundColor: isConnected ? const Color(0xFFB91C1C) : const Color(0xFF1D4ED8),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: Text(
                isConnected ? 'DISCONNECT NUMBER' : 'ACTIVATE NUMBER',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
              ),
            ),
          ),
        ],
      ),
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
