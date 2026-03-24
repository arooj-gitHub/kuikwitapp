import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../providers/instagram_provider.dart';
import '../../widgets/loading_widget.dart';
import 'instagram_auth_screen.dart';

class InstagramIntegrationScreen extends StatefulWidget {
  const InstagramIntegrationScreen({super.key});

  @override
  State<InstagramIntegrationScreen> createState() => _InstagramIntegrationScreenState();
}

class _InstagramIntegrationScreenState extends State<InstagramIntegrationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InstagramProvider>().loadAllAccounts();
    });
  }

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

    // Open WebView — waits until the EA access_token is captured from the redirect URL.
    final String? token = await navigator.push<String>(
      MaterialPageRoute(
        builder: (_) => InstagramAuthScreen(authUrl: url),
      ),
    );

    if (!mounted || token == null) return;

    // Mirror React web app: auto-sync ALL linked pages (no manual dialog).
    await provider.autoSyncInstagramPages(token);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InstagramProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.accounts.isEmpty && !provider.isAuthenticated) {
          return const LoadingWidget();
        }

        final isAuthenticated = provider.isAuthenticated;
        final hasAnyAccounts = provider.accounts.isNotEmpty;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            if (!isAuthenticated && !hasAnyAccounts) ...[
              _buildNoLoginState(provider),
            ] else if (isAuthenticated && !hasAnyAccounts) ...[
              _buildLoggedInNoAccountsState(provider),
            ] else if (hasAnyAccounts) ...[
              _buildAccountsConnectedState(provider),
            ],
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Instagram | Messenger',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(AppConstants.textColor),
          ),
        ),
      ],
    );
  }

  Widget _buildNoLoginState(InstagramProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE4405F), Color(0xFF833AB4), Color(0xFFFCAF45)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(60),
            ),
            child: const Center(
              child: Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 64,
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Connect your Instagram account',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF272525),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Connect your Facebook professional account to manage your Instagram business profiles and messages.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.4),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: provider.isLoading ? null : () => _connectInstagramWeb(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE4405F),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: Text(
                provider.isLoading ? 'Connecting...' : 'CONNECT WITH FACEBOOK',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoggedInNoAccountsState(InstagramProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // User profile section
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // User avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFE8E8E8),
                backgroundImage: provider.userProfile?['picture']?['data']?['url'] != null
                    ? NetworkImage(provider.userProfile!['picture']!['data']!['url'] as String)
                    : null,
                child: provider.userProfile?['picture']?['data']?['url'] == null
                    ? const Icon(
                        Icons.person,
                        size: 40,
                        color: Color(0xFF838383),
                      )
                    : null,
              ),
              const SizedBox(height: 12),
              // User name
              Text(
                provider.userProfile?['name']?.toString() ?? 'Instagram User',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF272525),
                ),
              ),
              const SizedBox(height: 16),
              // Disconnect and Add Accounts buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: provider.isLoading ? null : () {
                        provider.logout();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(AppConstants.primaryColor),
                        side: const BorderSide(color: Color(AppConstants.primaryColor)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Disconnect',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: provider.isLoading ? null : () => _connectInstagramWeb(),
                      icon: const Icon(Icons.add, size: 18, color: Colors.white),
                      label: const Text(
                        'Add Accounts',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(AppConstants.primaryColor),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // No Record Found
        Center(
          child: Column(
            children: [
              Icon(
                Icons.search_off,
                size: 64,
                color: Colors.grey[300],
              ),
              const SizedBox(height: 16),
              const Text(
                'No Record Found',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF838383),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Make sure you have a professional account linked to your Facebook page.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAccountsConnectedState(InstagramProvider provider) {
    final allAccounts = provider.accounts;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // User profile section with Disconnect and Add Accounts buttons
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // User avatar
              CircleAvatar(
                radius: 40,
                backgroundColor: const Color(0xFFE8E8E8),
                backgroundImage: provider.userProfile?['picture']?['data']?['url'] != null
                    ? NetworkImage(provider.userProfile!['picture']!['data']!['url'] as String)
                    : null,
                child: provider.userProfile?['picture']?['data']?['url'] == null
                    ? const Icon(
                        Icons.person,
                        size: 40,
                        color: Color(0xFF838383),
                      )
                    : null,
              ),
              const SizedBox(height: 12),
              // User name
              Text(
                provider.userProfile?['name']?.toString() ?? 'Instagram User',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF272525),
                ),
              ),
              const SizedBox(height: 16),
              // Disconnect and Add Accounts buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: provider.isLoading ? null : () {
                        provider.logout();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(AppConstants.primaryColor),
                        side: const BorderSide(color: Color(AppConstants.primaryColor)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Disconnect',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: provider.isLoading ? null : () => _connectInstagramWeb(),
                      icon: const Icon(Icons.add, size: 18, color: Colors.white),
                      label: const Text(
                        'Add Accounts',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(AppConstants.primaryColor),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // All Accounts List (both connected and unconnected)
        if (allAccounts.isNotEmpty) ...[
          const Text(
            'Available Accounts',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF272525),
            ),
          ),
          const SizedBox(height: 16),
          ...allAccounts.map((account) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildAccountCard(account, provider),
          )),
        ],
      ],
    );
  }

  Widget _buildAccountCard(account, InstagramProvider provider) {
    final initial = (account.name as String).isNotEmpty 
        ? (account.name as String)[0].toUpperCase() 
        : '?';
    
    final avatarColor = _getAvatarColor(initial);
    final textColor = _getTextColor(initial);
    final isConnected = account.isConnected ?? false;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: avatarColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  initial,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name as String,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF272525),
                    ),
                  ),
                  if (isConnected) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Connected',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (isConnected) ...[
              // Disconnect Account button
              ElevatedButton(
                onPressed: provider.isLoading
                    ? null
                    : () {
                        _showDisconnectDialog(context, account, provider);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFCCCC),
                  foregroundColor: const Color(0xFFCC0000),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Disconnect',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // Delete icon
              IconButton(
                onPressed: provider.isLoading
                    ? null
                    : () {
                        _showDeleteDialog(context, account, provider);
                      },
                icon: const Icon(
                  Icons.delete_outline,
                  color: Color(0xFF4D1277),
                  size: 24,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ] else ...[
              // Connect Account button
              ElevatedButton(
                onPressed: provider.isLoading
                    ? null
                    : () {
                        provider.addAndConnectAccount(account.id as String);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(AppConstants.primaryColor),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Connect Account',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showDisconnectDialog(BuildContext context, account, InstagramProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Disconnect Account'),
          content: Text('Are you sure you want to disconnect "${account.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.toggleAccountConnection(account.id as String, false);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Disconnect'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context, account, InstagramProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: Text('Are you sure you want to delete "${account.name}"? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.deleteAccount(account.id as String);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Color _getAvatarColor(String initial) {
    final colors = [
      const Color(0xFFE4405F), // Instagram pink
      const Color(0xFF833AB4), // Instagram purple
      const Color(0xFFFCAF45), // Instagram yellow
      const Color(0xFF4D1277), // Primary purple
      const Color(0xFF1877F2), // Facebook blue
    ];
    final index = initial.codeUnitAt(0) % colors.length;
    return colors[index];
  }

  Color _getTextColor(String initial) {
    return Colors.white;
  }
}
