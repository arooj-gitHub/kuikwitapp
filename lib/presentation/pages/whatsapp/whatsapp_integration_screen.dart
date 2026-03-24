/*
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../providers/whatsapp_provider.dart';
import '../widgets/loading_widget.dart';

class WhatsAppIntegrationScreen extends StatefulWidget {
  @override
  _WhatsAppIntegrationScreenState createState() => _WhatsAppIntegrationScreenState();
}

class _WhatsAppIntegrationScreenState extends State<WhatsAppIntegrationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WhatsAppProvider>().loadAllPages();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WhatsAppProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.pages.isEmpty && !provider.isAuthenticated) {
          return const LoadingWidget();
        }

        final isAuthenticated = provider.isAuthenticated;
        final hasAnyPages = provider.pages.isNotEmpty;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            if (!isAuthenticated && !hasAnyPages) ...[
              _buildNoLoginState(provider),
            ]
            else if (isAuthenticated && !hasAnyPages) ...[
              _buildLoggedInNoPagesState(provider),
            ]
            else if (isAuthenticated && hasAnyPages) ...[
              _buildPagesConnectedState(provider),
            ],
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'WhatsApp | Messenger',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(AppConstants.textColor),
          ),
        ),
      ],
    );
  }

  Widget _buildNoLoginState(WhatsAppProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF25D366), // WhatsApp green
              borderRadius: BorderRadius.circular(60),
            ),
            child: const Center(
              child: Icon(
                Icons.chat,
                color: Colors.white,
                size: 64,
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Connect your WhatsApp Business account',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF272525),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: provider.isLoading ? null : () async {
                // Authenticate with Facebook and load WhatsApp pages
                await provider.authenticateWithWhatsApp();
                
                // Wait for state to update and ensure pages are loaded
                await Future.delayed(const Duration(milliseconds: 500));
                
                // Check again if pages need to be loaded
                if (provider.isAuthenticated && provider.whatsappPages.isEmpty) {
                  debugPrint('📱 [WhatsApp Screen] Authenticated but pages empty, loading pages...');
                  await provider.loadWhatsAppPages();
                  await Future.delayed(const Duration(milliseconds: 300));
                }
                
                // After authentication, show phone number selection dialog if pages are available
                if (mounted) {
                  if (provider.whatsappPages.isNotEmpty) {
                    debugPrint('📱 [WhatsApp Screen] Showing dialog with ${provider.whatsappPages.length} pages');
                    _showWhatsAppAccountSelectionDialog(context, provider);
                  } else if (provider.isAuthenticated) {
                    // If authenticated but no WhatsApp pages, show message
                    debugPrint('⚠️ [WhatsApp Screen] Authenticated but no WhatsApp pages found');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No WhatsApp Business Accounts found. Please make sure you have WhatsApp Business Accounts linked to your Facebook pages and that you have granted the necessary permissions (whatsapp_business_messaging, whatsapp_business_management).'),
                        backgroundColor: Colors.orange,
                        duration: Duration(seconds: 5),
                      ),
                    );
                  } else if (provider.error != null) {
                    // Show error if authentication failed
                    debugPrint('❌ [WhatsApp Screen] Error: ${provider.error}');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(provider.error ?? 'Authentication failed'),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366), // WhatsApp green
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: Text(
                provider.isLoading ? 'Connecting...' : 'CONNECT WHATSAPP ACCOUNT',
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

  Widget _buildLoggedInNoPagesState(WhatsAppProvider provider) {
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
                color: Colors.black.withOpacity(0.05),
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
                provider.userProfile?['name']?.toString() ?? 'WhatsApp User',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF272525),
                ),
              ),
              const SizedBox(height: 16),
              // Disconnect and Add Pages buttons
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
                      onPressed: provider.isLoading ? null : () async {
                        // Check if already authenticated
                        if (provider.isAuthenticated && provider.whatsappPages.isNotEmpty) {
                          if (mounted) {
                            _showWhatsAppAccountSelectionDialog(context, provider);
                          }
                          return;
                        }
                        
                        // If authenticated but pages not loaded, load them
                        if (provider.isAuthenticated && provider.whatsappPages.isEmpty) {
                          await provider.loadWhatsAppPages();
                          await Future.delayed(const Duration(milliseconds: 300));
                          if (mounted && provider.whatsappPages.isNotEmpty) {
                            _showWhatsAppAccountSelectionDialog(context, provider);
                          }
                          return;
                        }
                        
                        // Authenticate with Facebook and load WhatsApp pages
                        await provider.authenticateWithWhatsApp();
                        
                        // Wait a bit for state to update
                        await Future.delayed(const Duration(milliseconds: 300));
                        
                        // After authentication, show phone number selection dialog if pages are available
                        if (mounted && provider.whatsappPages.isNotEmpty) {
                          _showWhatsAppAccountSelectionDialog(context, provider);
                        }
                      },
                      icon: const Icon(Icons.add, size: 18, color: Colors.white),
                      label: const Text(
                        'Add Pages',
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
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPagesConnectedState(WhatsAppProvider provider) {
    final allPages = provider.pages;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // User profile section with Disconnect and Add Pages buttons
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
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
                provider.userProfile?['name']?.toString() ?? 'WhatsApp User',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF272525),
                ),
              ),
              const SizedBox(height: 16),
              // Disconnect and Add Pages buttons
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
                      onPressed: provider.isLoading ? null : () async {
                        // Check if already authenticated
                        if (provider.isAuthenticated && provider.whatsappPages.isNotEmpty) {
                          if (mounted) {
                            _showWhatsAppAccountSelectionDialog(context, provider);
                          }
                          return;
                        }
                        
                        // If authenticated but pages not loaded, load them
                        if (provider.isAuthenticated && provider.whatsappPages.isEmpty) {
                          await provider.loadWhatsAppPages();
                          await Future.delayed(const Duration(milliseconds: 300));
                          if (mounted && provider.whatsappPages.isNotEmpty) {
                            _showWhatsAppAccountSelectionDialog(context, provider);
                          }
                          return;
                        }
                        
                        // Authenticate with Facebook and load WhatsApp pages
                        await provider.authenticateWithWhatsApp();
                        
                        // Wait a bit for state to update
                        await Future.delayed(const Duration(milliseconds: 300));
                        
                        // After authentication, show phone number selection dialog if pages are available
                        if (mounted && provider.whatsappPages.isNotEmpty) {
                          _showWhatsAppAccountSelectionDialog(context, provider);
                        }
                      },
                      icon: const Icon(Icons.add, size: 18, color: Colors.white),
                      label: const Text(
                        'Add Pages',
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
        // All Pages List (both connected and unconnected)
        if (allPages.isNotEmpty) ...[
          const Text(
            'Available Pages',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF272525),
            ),
          ),
          const SizedBox(height: 16),
          ...allPages.map((page) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildPageCard(page, provider),
          )),
        ],
      ],
    );
  }

  Widget _buildPageCard(facebookPage, WhatsAppProvider provider) {
    final initial = facebookPage.name.isNotEmpty 
        ? facebookPage.name[0].toUpperCase() 
        : '?';
    
    final avatarColor = _getAvatarColor(initial);
    final textColor = _getTextColor(initial);
    final isConnected = facebookPage.isConnected ?? false;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
                    facebookPage.name,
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
            const SizedBox(width: 12),
            if (isConnected) ...[
              ElevatedButton(
                onPressed: provider.isLoading
                    ? null
                    : () {
                        _showDisconnectDialog(context, facebookPage, provider);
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
              IconButton(
                onPressed: provider.isLoading
                    ? null
                    : () {
                        _showDeleteDialog(context, facebookPage, provider);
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
              ElevatedButton(
                onPressed: provider.isLoading
                    ? null
                    : () {
                        provider.addAndConnectPage(facebookPage.id);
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
                  'Connect Page',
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

  void _showWhatsAppAccountSelectionDialog(BuildContext context, WhatsAppProvider provider) {
    final whatsappPages = provider.whatsappPages;
    final connectedPageIds = provider.pages
        .where((page) => page.isSelected)
        .map((page) => page.id)
        .toSet();
    
    final unconnectedPages = whatsappPages
        .where((page) => !connectedPageIds.contains(page.id))
        .toList();
    
    if (unconnectedPages.isEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('No Pages Available'),
            content: Text(
              whatsappPages.isEmpty
                  ? 'No WhatsApp Business Accounts found. Please make sure you have WhatsApp Business Accounts linked to your Facebook pages.'
                  : 'All your WhatsApp Business Accounts are already connected.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxHeight: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFE8E8E8)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Phone Number to Connect',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF272525),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: unconnectedPages.length,
                    padding: const EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      final page = unconnectedPages[index];
                      final initial = page.name.isNotEmpty 
                          ? page.name[0].toUpperCase() 
                          : '?';
                      final avatarColor = _getAvatarColor(initial);
                      final textColor = _getTextColor(initial);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE8E8E8)),
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: avatarColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                initial,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            page.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF272525),
                            ),
                          ),
                          trailing: ElevatedButton(
                            onPressed: provider.isLoading
                                ? null
                                : () {
                                    Navigator.of(context).pop();
                                    provider.addAndConnectPage(page.id);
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
                              'Connect',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDisconnectDialog(BuildContext context, facebookPage, WhatsAppProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Disconnect Page'),
          content: Text('Are you sure you want to disconnect "${facebookPage.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.togglePageConnection(facebookPage.id, false);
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

  void _showDeleteDialog(BuildContext context, facebookPage, WhatsAppProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Page'),
          content: Text('Are you sure you want to delete "${facebookPage.name}"? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.deletePage(facebookPage.id);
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
      const Color(0xFFADD8E6), // Light blue
      const Color(0xFFFFC0CB), // Light pink
      const Color(0xFF90EE90), // Light green
      const Color(0xFFFFE4B5), // Light yellow
      const Color(0xFFDDA0DD), // Light purple
      const Color(0xFFF0E68C), // Light khaki
    ];
    final index = initial.codeUnitAt(0) % colors.length;
    return colors[index];
  }

  Color _getTextColor(String initial) {
    final colors = [
      const Color(0xFF0066CC), // Dark blue
      const Color(0xFFCC0066), // Dark pink
      const Color(0xFF006600), // Dark green
      const Color(0xFFCC6600), // Dark yellow
      const Color(0xFF6600CC), // Dark purple
      const Color(0xFF666600), // Dark khaki
    ];
    final index = initial.codeUnitAt(0) % colors.length;
    return colors[index];
  }
}
*/
