import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/instagram_provider.dart';
import '../../widgets/social_integration_dialogs.dart';
import '../../widgets/premium_loading_overlay.dart';
import 'instagram_auth_screen.dart';

class InstagramManagementScreen extends StatefulWidget {
  const InstagramManagementScreen({super.key});

  @override
  State<InstagramManagementScreen> createState() => _InstagramManagementScreenState();
}

class _InstagramManagementScreenState extends State<InstagramManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InstagramProvider>().loadAllAccounts();
    });
  }

  /// Step 1: Open Facebook OAuth WebView → capture short-lived token.
  /// Step 2: Exchange token → call /me/accounts → get FB pages linked to Instagram.
  /// Step 3: Show page selection dialog.
  /// Step 4: Add only the pages the user selected.
  Future<void> _connectInstagramWeb() async {
    final provider = context.read<InstagramProvider>();
    final navigator = Navigator.of(context);

    final String? url = await provider.getInstagramAuthUrl();

    if (url == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not generate login URL')),
      );
      return;
    }

    final String? token = await navigator.push<String>(
      MaterialPageRoute(
        builder: (_) => InstagramAuthScreen(authUrl: url),
      ),
    );

    if (!mounted || token == null) return;

    final pages = await provider.handleInstagramWebViewSuccess(token);

    if (!mounted) return;

    if (pages.isEmpty) {
      return;
    }

    _showPageSelectionDialog(context, pages);
  }

  void _showPageSelectionDialog(BuildContext ctx, List pages) {
    final selectedIds = <String>{...pages.map((p) => p.id as String)};

    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            final provider = ctx.read<InstagramProvider>();
            final allSelected = selectedIds.length == pages.length;

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                   Row(
                    children: [
                      const Icon(Icons.camera_alt, color: Color(0xFFE1306C), size: 22),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Select Pages',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800]),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${pages.length} page(s) found with linked Instagram.',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 300,
                child: Column(
                  children: [
                    InkWell(
                      onTap: () {
                        setDialogState(() {
                          if (allSelected) {
                            selectedIds.clear();
                          } else {
                            selectedIds.addAll(pages.map((p) => p.id as String));
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Icon(
                              allSelected ? Icons.check_box : Icons.check_box_outline_blank,
                              color: const Color(0xFFE1306C),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              allSelected ? 'Deselect All' : 'Select All',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFE1306C)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: pages.length,
                        itemBuilder: (context, index) {
                          final account = pages[index];
                          final isSelected = selectedIds.contains(account.id as String);
                          final picUrl = account.picture as String?;

                          return CheckboxListTile(
                            activeColor: const Color(0xFFE1306C),
                            value: isSelected,
                            title: Text(account.name as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                            secondary: CircleAvatar(
                              radius: 18,
                              backgroundImage: (picUrl != null && picUrl.isNotEmpty) ? NetworkImage(picUrl) : null,
                              child: (picUrl == null || picUrl.isEmpty) ? const Icon(Icons.camera_alt, size: 16) : null,
                            ),
                            onChanged: (val) {
                              setDialogState(() {
                                if (val == true) {
                                  selectedIds.add(account.id as String);
                                } else {
                                  selectedIds.remove(account.id as String);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE1306C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: selectedIds.isEmpty ? null : () async {
                    Navigator.pop(dialogContext);
                    await provider.syncSelectedAccounts(selectedIds.toList());
                  },
                  child: const Text('Add Accounts'),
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
        child: Consumer<InstagramProvider>(
          builder: (context, provider, _) {
            return Stack(
              children: [
                PopScope(
                  canPop: !provider.isSyncing,
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverAppBar(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        pinned: true,
                        leading: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 18),
                          onPressed: () => Navigator.pop(context),
                        ),
                        title: const Text(
                          'Instagram Channels',
                          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 18),
                        ),
                        actions: [
                          IconButton(
                            icon: const Icon(Icons.refresh, color: Colors.black87, size: 20),
                            onPressed: () => provider.loadAllAccounts(),
                          ),
                        ],
                      ),

                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildHeader(provider),
                              const SizedBox(height: 24),
                              if (provider.isLoading && provider.accounts.isEmpty)
                                const Center(child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 100),
                                  child: CircularProgressIndicator(color: Color(0xFFE1306C)),
                                ))
                              else if (provider.accounts.isEmpty)
                                _buildEmptyState(provider)
                              else
                                _buildAccountsList(provider),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                PremiumLoadingOverlay(
                  isVisible: provider.isSyncing || (provider.isLoading && provider.accounts.isNotEmpty),
                  message: provider.isSyncing ? "Syncing accounts..." : "Loading...",
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(InstagramProvider provider) {
    final profile = provider.userProfile;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF833AB4), Color(0xFFE1306C), Color(0xFFFD1D1D)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE1306C).withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFFF0F0F0),
                  backgroundImage: profile?['picture']?['data']?['url'] != null
                      ? NetworkImage(profile!['picture']['data']['url'] as String)
                      : null,
                  child: profile?['picture']?['data']?['url'] == null
                      ? const Icon(Icons.camera_alt, color: Color(0xFFE1306C), size: 30)
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile != null ? (profile['name']?.toString() ?? 'Instagram User') : 'Not connected',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile != null ? 'Manage your connected pages' : 'Connect to manage Instagram pages',
                      style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              if (profile != null)
                Expanded(
                  child: _buildHeaderAction(
                    label: 'Disconnect',
                    icon: Icons.link_off,
                    onTap: () => SocialIntegrationDialogs.showLogoutDialog(
                      context: context,
                      platform: IntegrationPlatform.instagram,
                      onConfirm: () => provider.logout(),
                    ),
                    isPrimary: false,
                  ),
                ),
              if (profile != null) const SizedBox(width: 12),
              Expanded(
                child: _buildHeaderAction(
                  label: profile == null ? 'Connect Account' : 'Add Accounts',
                  icon: profile == null ? Icons.link : Icons.add,
                  onTap: () => _connectInstagramWeb(),
                  isPrimary: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderAction({required String label, required IconData icon, required VoidCallback onTap, required bool isPrimary}) {
    return ElevatedButton.icon(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? Colors.white : Colors.white.withOpacity(0.2),
        foregroundColor: isPrimary ? const Color(0xFFE1306C) : Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
    );
  }

  Widget _buildEmptyState(InstagramProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFFFF1F4), borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.camera_alt_outlined, color: Color(0xFFE1306C), size: 36),
          ),
          const SizedBox(height: 20),
          const Text(
            'No Accounts Connected',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: Color(0xFF1A1A1A)),
          ),
          const SizedBox(height: 10),
          Text(
            'Connect your professional Instagram account to manage conversations from one place.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600], fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _connectInstagramWeb,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE1306C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text('Connect with Facebook', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountsList(InstagramProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Connected accounts',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF1A1A1A)),
        ),
        const SizedBox(height: 16),
        ...provider.accounts.map((account) => _buildAccountTile(account, provider)),
      ],
    );
  }

  Widget _buildAccountTile(dynamic account, InstagramProvider provider) {
    final isConnected = (account.isConnected == true);
    final initial = account.name.isNotEmpty ? account.name[0].toUpperCase() : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: const Color(0xFFFFF1F4),
          child: Text(initial, style: const TextStyle(color: Color(0xFFE1306C), fontWeight: FontWeight.bold)),
        ),
        title: Text(
          account.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isConnected ? const Color(0xFFE6F4EA) : const Color(0xFFFFF4E5),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                isConnected ? 'Active' : 'Inactive',
                style: TextStyle(
                  color: isConnected ? const Color(0xFF137333) : const Color(0xFFB06000),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: isConnected,
              activeColor: const Color(0xFFE1306C),
              onChanged: (value) {
                if (value) {
                  SocialIntegrationDialogs.showConnectDialog(
                    context: context,
                    itemName: account.name,
                    platform: IntegrationPlatform.instagram,
                    onConfirm: () => provider.toggleAccountConnection(account.id, true),
                  );
                } else {
                  SocialIntegrationDialogs.showDisconnectDialog(
                    context: context,
                    itemName: account.name,
                    platform: IntegrationPlatform.instagram,
                    onConfirm: () => provider.toggleAccountConnection(account.id, false),
                  );
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.grey, size: 22),
              onPressed: () => SocialIntegrationDialogs.showDeleteDialog(
                context: context,
                itemName: account.name,
                platform: IntegrationPlatform.instagram,
                onConfirm: () => provider.deleteAccount(account.id),
              ),
            ),
          ],
        ),
      ),
    );
  }
}