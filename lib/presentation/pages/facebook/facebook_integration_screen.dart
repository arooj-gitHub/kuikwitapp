/*
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../providers/facebook_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class FacebookIntegrationScreen extends StatefulWidget {
  @override
  _FacebookIntegrationScreenState createState() => _FacebookIntegrationScreenState();
}

class _FacebookIntegrationScreenState extends State<FacebookIntegrationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load all pages from backend when screen opens
      context.read<FacebookProvider>().loadAllPages();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FacebookProvider>(
      builder: (context, provider, child) {
        // Force rebuild when pages change
        final pagesKey = ValueKey('pages_${provider.pages.length}_${provider.pages.map((p) => p.id).join(',')}');
        // Debug logging
        debugPrint('🔵 [FacebookIntegrationScreen] Building UI');
        debugPrint('🔵 [FacebookIntegrationScreen] isLoading: ${provider.isLoading}');
        debugPrint('🔵 [FacebookIntegrationScreen] pages count: ${provider.pages.length}');
        debugPrint('🔵 [FacebookIntegrationScreen] isAuthenticated: ${provider.isAuthenticated}');
        if (provider.pages.isNotEmpty) {
          debugPrint('🔵 [FacebookIntegrationScreen] Page IDs: ${provider.pages.map((p) => p.id).toList()}');
          debugPrint('🔵 [FacebookIntegrationScreen] Page names: ${provider.pages.map((p) => p.name).toList()}');
        }
        
        if (provider.isLoading && provider.pages.isEmpty && !provider.isAuthenticated) {
          return const LoadingWidget();
        }

        // Determine the current state
        final isAuthenticated = provider.isAuthenticated;
        final hasAnyPages = provider.pages.isNotEmpty;
        final hasConnectedPages = provider.pages.any((page) => page.isSelected);
        
        debugPrint('🔵 [FacebookIntegrationScreen] State check - isAuthenticated: $isAuthenticated, hasAnyPages: $hasAnyPages');
        debugPrint('🔵 [FacebookIntegrationScreen] Will show State 1: ${!isAuthenticated && !hasAnyPages}');
        debugPrint('🔵 [FacebookIntegrationScreen] Will show State 2: ${isAuthenticated && !hasAnyPages}');
        debugPrint('🔵 [FacebookIntegrationScreen] Will show State 3: ${isAuthenticated && hasAnyPages}');
        debugPrint('🔵 [FacebookIntegrationScreen] Will show State 4: ${!isAuthenticated && hasAnyPages}');

        return ListView(
          key: pagesKey,
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            // State 1: No account login and no pages
            if (!isAuthenticated && !hasAnyPages) ...[
              _buildNoLoginState(provider),
            ]
            // State 2: Account logged in but no pages at all
            else if (isAuthenticated && !hasAnyPages) ...[
              _buildLoggedInNoPagesState(provider),
            ]
            // State 3: Account logged in and has pages (connected or not)
            else if (isAuthenticated && hasAnyPages) ...[
              Builder(
                builder: (context) {
                  debugPrint('🔵 [FacebookIntegrationScreen] Rendering State 3: Pages Connected State');
                  debugPrint('🔵 [FacebookIntegrationScreen] Provider pages count in State 3: ${provider.pages.length}');
                  return _buildPagesConnectedState(provider);
                },
              ),
            ]
            // State 4: Not authenticated but has pages in backend (show pages with auth prompt)
            else if (!isAuthenticated && hasAnyPages) ...[
              _buildAuthenticationSection(provider),
              const Divider(height: 32),
              _buildPagesSection(provider),
            ]
            // Fallback: Show authentication section
            else ...[
              _buildAuthenticationSection(provider),
              if (isAuthenticated) ...[
                const Divider(height: 32),
                _buildPagesSection(provider),
              ],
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
       */
/* Image.asset(
          "assets/images/mes.png",
          height: 45,
          width: 45,
        ),
        const SizedBox(height: 10),*//*

        const Text(
          'Facebook | Messenger',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(AppConstants.textColor),
          ),
        ),
       */
/* const SizedBox(height: 8),
        const Text(
          'Handle your Messenger conversations directly in your Kuikwit panel and answer customer questions.',
          style: TextStyle(
            color: Color(AppConstants.secondaryTextColor),
            fontSize: 14,
          ),
        ),*//*

      ],
    );
  }

  // State 1: No account login and no pages
  Widget _buildNoLoginState(FacebookProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          // Facebook logo/icon
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF1877F2), // Facebook blue
              borderRadius: BorderRadius.circular(60),
            ),
            child: const Center(
              child: Text(
                'f',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Connect your Facebook pages',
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
              onPressed: provider.isLoading ? null : () {
                provider.authenticateWithFacebookAccount();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1877F2), // Facebook blue
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: Text(
                provider.isLoading ? 'Connecting...' : 'CONNECT FACEBOOK ACCOUNT',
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

  // State 2: Account logged in but no pages connected
  Widget _buildLoggedInNoPagesState(FacebookProvider provider) {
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
                provider.userProfile?['name']?.toString() ?? 'Facebook User',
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
                        _showLogoutDialog(context, provider);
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
                        // Authenticate with Facebook and load pages
                        await provider.authenticateWithFacebookAccount();
                        // After authentication, show page selection dialog if pages are available
                        if (mounted && provider.facebookPages.isNotEmpty) {
                          _showPageSelectionDialog(context, provider);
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

  // State 3: Pages connected
  Widget _buildPagesConnectedState(FacebookProvider provider) {
    final allPages = provider.pages;
    debugPrint('🔵 [_buildPagesConnectedState] Building with ${allPages.length} pages');
    if (allPages.isNotEmpty) {
      debugPrint('🔵 [_buildPagesConnectedState] Page details:');
      for (final page in allPages) {
        debugPrint('  - ${page.name} (ID: ${page.id}, Connected: ${page.isSelected})');
      }
    }
    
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
                provider.userProfile?['name']?.toString() ?? 'Facebook User',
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
                        _showLogoutDialog(context, provider);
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
                        // Authenticate with Facebook and load pages
                        await provider.authenticateWithFacebookAccount();
                        // After authentication, show page selection dialog if pages are available
                        if (mounted && provider.facebookPages.isNotEmpty) {
                          _showPageSelectionDialog(context, provider);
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
        // Always show pages section if we have pages
        ...(() {
          debugPrint('🔵 [_buildPagesConnectedState] Building pages list, allPages.length: ${allPages.length}');
          if (allPages.isEmpty) {
            debugPrint('⚠️ [_buildPagesConnectedState] allPages is empty!');
            return <Widget>[
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'No pages available',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF838383),
                    ),
                  ),
                ),
              ),
            ];
          }
          
          debugPrint('🔵 [_buildPagesConnectedState] Rendering ${allPages.length} pages');
          for (final page in allPages) {
            debugPrint('🔵 [_buildPagesConnectedState] Page: ${page.name} (ID: ${page.id})');
          }
          
          return <Widget>[
            const Text(
              'Available Pages',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF272525),
              ),
            ),
            const SizedBox(height: 16),
            ...allPages.map((page) {
              debugPrint('🔵 [_buildPagesConnectedState] Creating widget for: ${page.name}');
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildPageCard(page, provider),
              );
            }),
          ];
        })(),
      ],
    );
  }

  Widget _buildAuthenticationSection(FacebookProvider provider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Facebook Authentication',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            if (!provider.isAuthenticated) ...[
              const Text(
                'Connect your Facebook account to manage your pages.',
                style: TextStyle(
                  color: Color(AppConstants.secondaryTextColor),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: provider.isLoading ? null : () {
                    provider.authenticateWithFacebookAccount();
                  },
                  icon: const Icon(Icons.facebook, color: Colors.white),
                  label: Text(
                    provider.isLoading ? 'Connecting...' : 'Login or Connect to Facebook',
                    style: const TextStyle(
                      fontSize: 16,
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
                  ),
                ),
              ),
            ] else ...[
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Facebook account connected',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (provider.userProfile != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Welcome, ${provider.userProfile!['name'] ?? 'User'}!',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(AppConstants.secondaryTextColor),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: provider.isLoading ? null : () {
                      _showLogoutDialog(context, provider);
                    },
                    icon: const Icon(Icons.logout, color: Colors.red),
                    tooltip: 'Logout from Facebook',
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPagesSection(FacebookProvider provider) {
    // Show all pages (both connected and not connected)
    final allPages = provider.pages;
    
    if (allPages.isEmpty && provider.isAuthenticated) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Available Pages',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF272525),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    'No pages found',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(AppConstants.secondaryTextColor),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: provider.isLoading ? null : () {
                        provider.authenticateWithFacebookAccount();
                      },
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text(
                        'Refresh Pages',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(AppConstants.primaryColor),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (allPages.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Available Pages',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF272525),
              ),
            ),
            TextButton.icon(
              onPressed: provider.isLoading ? null : () async {
                debugPrint('🔵 [Add Page Button] Button clicked');
                debugPrint('🔵 [Add Page Button] Current Facebook pages count: ${provider.facebookPages.length}');
                debugPrint('🔵 [Add Page Button] Current backend pages count: ${provider.pages.length}');
                
                // Check if already authenticated
                if (provider.isAuthenticated && provider.facebookPages.isNotEmpty) {
                  debugPrint('🔵 [Add Page Button] Already authenticated, showing dialog directly');
                  if (mounted) {
                    _showPageSelectionDialog(context, provider);
                  } else {
                    debugPrint('⚠️ [Add Page Button] Widget not mounted');
                  }
                  return;
                }
                
                // Authenticate with Facebook and load pages
                debugPrint('🔵 [Add Page Button] Starting authentication');
                await provider.authenticateWithFacebookAccount();
                debugPrint('🔵 [Add Page Button] After authentication, Facebook pages count: ${provider.facebookPages.length}');
                debugPrint('🔵 [Add Page Button] After authentication, backend pages count: ${provider.pages.length}');
                debugPrint('🔵 [Add Page Button] Is authenticated: ${provider.isAuthenticated}');
                debugPrint('🔵 [Add Page Button] Is mounted: $mounted');
                
                // Wait a bit for state to update
                await Future.delayed(const Duration(milliseconds: 300));
                
                // After authentication, show page selection dialog if pages are available
                if (mounted && provider.facebookPages.isNotEmpty) {
                  debugPrint('🔵 [Add Page Button] Showing page selection dialog');
                  _showPageSelectionDialog(context, provider);
                } else {
                  debugPrint('⚠️ [Add Page Button] No pages available or not mounted. Pages: ${provider.facebookPages.length}, Mounted: $mounted');
                  if (provider.facebookPages.isEmpty) {
                    debugPrint('⚠️ [Add Page Button] No Facebook pages loaded from Graph API');
                  }
                }
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Page'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(AppConstants.primaryColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...allPages.map((page) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildPageCard(page, provider),
        )),
      ],
    );
  }

  Widget _buildPageCard(facebookPage, FacebookProvider provider) {
    // Get first letter of page name for avatar
    final initial = facebookPage.name.isNotEmpty 
        ? facebookPage.name[0].toUpperCase() 
        : '?';
    
    // Generate color based on initial (for consistent colors)
    final avatarColor = _getAvatarColor(initial);
    final textColor = _getTextColor(initial);
    
    final isConnected = facebookPage.isSelected ?? false;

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
            // Avatar with initial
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
            // Page name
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
            // Connect/Disconnect button based on connection status
            if (isConnected) ...[
              // Disconnect Page button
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

              // Delete icon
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
              // Connect Page button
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

  Color _getAvatarColor(String initial) {
    // Generate consistent colors based on initial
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
    // Generate consistent dark colors based on initial
    final colors = [
      const Color(0xFF0066CC), // Dark blue
      const Color(0xFFCC0066), // Dark pink
      const Color(0xFF006600), // Dark green
      const Color(0xFFCC9900), // Dark yellow
      const Color(0xFF6600CC), // Dark purple
      const Color(0xFFCC9900), // Dark khaki
    ];
    final index = initial.codeUnitAt(0) % colors.length;
    return colors[index];
  }

  void _showDisconnectDialog(BuildContext context, facebookPage, FacebookProvider provider) {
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

  void _showDeleteDialog(BuildContext context, facebookPage, FacebookProvider provider) {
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

  void _showLogoutDialog(BuildContext context, FacebookProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout from Facebook'),
          content: const Text('Are you sure you want to logout from Facebook? This will disconnect all your pages.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.logout();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  void _showPageSelectionDialog(BuildContext context, FacebookProvider provider) {
    debugPrint('🔵 [_showPageSelectionDialog] Opening page selection dialog');
    // Get pages from Facebook Graph API (these are the available pages to connect)
    final facebookPages = provider.facebookPages;
    debugPrint('🔵 [_showPageSelectionDialog] Facebook pages from Graph API: ${facebookPages.length}');
    debugPrint('🔵 [_showPageSelectionDialog] Facebook page IDs: ${facebookPages.map((p) => p.id).toList()}');
    
    // Get connected page IDs from backend
    final backendPages = provider.pages;
    debugPrint('🔵 [_showPageSelectionDialog] Backend pages: ${backendPages.length}');
    debugPrint('🔵 [_showPageSelectionDialog] Backend page IDs: ${backendPages.map((p) => p.id).toList()}');
    
    final connectedPageIds = backendPages
        .where((page) => page.isSelected)
        .map((page) => page.id)
        .toSet();
    debugPrint('🔵 [_showPageSelectionDialog] Connected page IDs: $connectedPageIds');
    
    // Filter out already connected pages
    final unconnectedPages = facebookPages
        .where((page) => !connectedPageIds.contains(page.id))
        .toList();
    debugPrint('🔵 [_showPageSelectionDialog] Unconnected pages after filtering: ${unconnectedPages.length}');
    debugPrint('🔵 [_showPageSelectionDialog] Unconnected page IDs: ${unconnectedPages.map((p) => p.id).toList()}');
    
    // If no pages available or all pages are connected, show a message
    if (unconnectedPages.isEmpty) {
      debugPrint('⚠️ [_showPageSelectionDialog] No unconnected pages available');
      debugPrint('⚠️ [_showPageSelectionDialog] Facebook pages empty: ${facebookPages.isEmpty}');
      debugPrint('⚠️ [_showPageSelectionDialog] All pages connected: ${facebookPages.isNotEmpty && connectedPageIds.length == facebookPages.length}');
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('No Pages Available'),
            content: Text(
              facebookPages.isEmpty
                  ? 'No Facebook pages found. Please make sure you have pages associated with your Facebook account.'
                  : 'All your Facebook pages are already connected.',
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
                // Header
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
                        'Select Page to Connect',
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
                // Pages List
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
}
*/
