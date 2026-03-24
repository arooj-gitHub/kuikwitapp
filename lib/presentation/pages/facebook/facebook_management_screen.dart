import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/helper_functions.dart';
import '../../providers/facebook_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/premium_loading_overlay.dart';
import '../../widgets/social_integration_dialogs.dart';
import 'facebook_auth_screen.dart';


class FacebookManagementScreen extends StatefulWidget {
  const FacebookManagementScreen({super.key});

  @override
  State<FacebookManagementScreen> createState() =>
      _FacebookManagementScreenState();
}

class _FacebookManagementScreenState extends State<FacebookManagementScreen> {
  @override
  void initState() {
    super.initState();
    // Load existing pages once the widget is mounted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FacebookProvider>().loadAllPages();
    });
  }

  // ── Native Authentication Flow (Native SDK) ──────────────────────────────────
  Future<void> _connectFacebook() async {
    final provider = context.read<FacebookProvider>();

    try {
      debugPrint('🔵 [FB Screen] Initiating native authentication flow');
      await provider.authenticateWithFacebook();
    } catch (e) {
      debugPrint('❌ [FB Screen] Native auth error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Native login failed. Try using the Browser option.')),
      );
    }
  }

  // ── Browser-based Authentication Flow (WebView) ──────────────────────────────
  Future<void> _connectFacebookWeb() async {
    final provider = context.read<FacebookProvider>();
    final String? url = await provider.getFacebookAuthUrl();

    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not generate login URL')),
      );
      return;
    }

    final String? token = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => FacebookWebViewScreen(authUrl: url)),
    );

    if (!mounted || token == null) return;

    await provider.handleFacebookWebViewSuccess(token);
  }

  // ── Page Selection Dialog ──────────────────────────────────────────────────
  void _showSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final provider = context.watch<FacebookProvider>();
            final pending = provider.pendingPages;

            // Local state for checkboxes in the dialog
            final selectedIds = <String>{};

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.facebook, color: Color(0xFF1877F2)),
                  SizedBox(width: 10),
                  Text('Select Pages', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 300,
                child: pending.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                  shrinkWrap: true,
                  itemCount: pending.length,
                  itemBuilder: (context, index) {
                    final page = pending[index];
                    final isSelected = selectedIds.contains(page.id);

                    return CheckboxListTile(
                      activeColor: const Color(0xFF1877F2),
                      value: isSelected,
                      title: Text(page.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      secondary: CircleAvatar(
                        radius: 16,
                        backgroundImage: page.picture != null ? NetworkImage(page.picture!) : null,
                        child: page.picture == null ? const Icon(Icons.flag, size: 16) : null,
                      ),
                      onChanged: (val) {
                        setDialogState(() {
                          if (val == true) {
                            selectedIds.add(page.id);
                          } else {
                            selectedIds.remove(page.id);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1877F2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: selectedIds.isEmpty ? null : () async {
                    Navigator.pop(context);
                    await provider.syncSelectedPages(selectedIds.toList());
                  },
                  child: const Text('Add Pages'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        child: Consumer<FacebookProvider>(
          builder: (context, provider, _) {
            return Stack(
              children: [
                PopScope(
                  canPop: !provider.isSyncing,
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // App bar
                      SliverAppBar(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        pinned: true,
                        leading: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.black87,
                            size: 18,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        title: const Text(
                          'Facebook Channels',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                        ),
                      ),

                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildHeader(provider),
                              const SizedBox(height: 24),
                              if (provider.isInitialLoading && provider.pages.isEmpty)
                                const Center(child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 100),
                                  child: LoadingWidget(),
                                ))
                              else if (provider.pages.isEmpty)
                                _buildEmptyState(provider)
                              else
                                _buildPagesList(provider),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Premium Overlay ───────────────────────────────────────
                PremiumLoadingOverlay(
                  isVisible: provider.isSyncing || provider.isInitialLoading,
                  message: provider.isSyncing ? "Syncing pages..." : "Loading...",
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Header card ────────────────────────────────────────────────────────────
  Widget _buildHeader(FacebookProvider provider) {
    final profile = provider.userProfile;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1877F2), Color(0xFF0C56B3)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white.withOpacity(0.15),
            backgroundImage: profile?['picture']?['data']?['url'] != null
                ? NetworkImage(profile!['picture']['data']['url'])
                : null,
            child: profile?['picture']?['data']?['url'] == null
                ? const Icon(Icons.facebook, color: Colors.white, size: 30)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile != null
                      ? (profile['name'] ?? 'Facebook User')
                      : 'Not connected',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile != null
                      ? 'Tap "Add pages" to sync more pages.'
                      : 'Connect your Facebook account to manage business pages.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                  ),
                ), ElevatedButton.icon(
                  onPressed: provider.isSyncing ? null : _connectFacebook,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1877F2),
                    elevation: 0,
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  icon: Icon(profile == null ? Icons.link : Icons.add, size: 18),
                  label: Text(
                    profile == null ? 'Connect' : 'Add pages',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),


        ],
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmptyState(FacebookProvider provider) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Column(
            children: [
              Icon(Icons.devices_other_rounded,
                  color: Color(0xFF1877F2), size: 32),
              SizedBox(height: 12),
              Text(
                'No Facebook pages connected yet',
                textAlign: TextAlign.center,
                style:
                TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              SizedBox(height: 6),
              Text(
                'Connect your Facebook account to sync business pages and manage conversations from one place.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: provider.isSyncing ? null : _connectFacebook,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1877F2),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999)),
            ),
            child: const Text(
              'Connect with Facebook',
              style:
              TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: provider.isSyncing ? null : _connectFacebookWeb,
          child: const Text(
            'Trouble with the app? Use Browser instead',
            style: TextStyle(
              fontSize: 12,
              color: Colors.black54,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  // ── Pages list ─────────────────────────────────────────────────────────────
  Widget _buildPagesList(FacebookProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Connected pages',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 12),
        ...provider.pages.map(
              (page) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListTile(
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFEEF2FF),
                backgroundImage: (page.picture != null &&
                    page.picture!.isNotEmpty)
                    ? NetworkImage(page.picture!)
                    : null,
                child: (page.picture == null || page.picture!.isEmpty)
                    ? const Icon(Icons.flag_rounded,
                    color: Color(0xFF1877F2), size: 20)
                    : null,
              ),
              title: Text(
                page.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: page.isSelected
                            ? const Color(0xFFE6F4EA)
                            : const Color(0xFFFFF4E5),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        page.isSelected ? 'Active' : 'Disconnected',
                        style: TextStyle(
                          color: page.isSelected
                              ? const Color(0xFF137333)
                              : const Color(0xFFB06000),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                  ],
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Switch(
                        value: page.isSelected,
                        activeColor: const Color(0xFF1877F2),
                        onChanged: provider.isSyncing || provider.isInitialLoading
                            ? null
                            : (value) => _onToggleConnection(provider, page, value),
                      ),

                    ],
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                    onPressed: provider.isSyncing || provider.isInitialLoading
                        ? null
                        : () => _onDeletePage(provider, page),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _onToggleConnection(FacebookProvider provider, dynamic page, bool value) {
    if (value) {
      SocialIntegrationDialogs.showConnectDialog(
        context: context,
        itemName: page.name,
        platform: IntegrationPlatform.facebook,
        onConfirm: () => provider.togglePageConnection(page.id, true, page.name),
      );
    } else {
      SocialIntegrationDialogs.showDisconnectDialog(
        context: context,
        itemName: page.name,
        platform: IntegrationPlatform.facebook,
        onConfirm: () => provider.togglePageConnection(page.id, false, page.name),
      );
    }
  }

  void _onDeletePage(FacebookProvider provider, dynamic page) {
    SocialIntegrationDialogs.showDeleteDialog(
      context: context,
      itemName: page.name,
      platform: IntegrationPlatform.facebook,
      onConfirm: () => provider.deletePage(page.id, page.name),
    );
  }

}
