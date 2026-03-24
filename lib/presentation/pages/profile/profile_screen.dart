import 'dart:io';
import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../core/services/profile_image_service.dart';
import '../../../data/models/user_model.dart';
import '../../../domain/repositories/profile_repository.dart';
import 'widgets/profile_header.dart';
import 'widgets/personal_info_section.dart';
import 'widgets/password_section.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/premium_loading_overlay.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _editMode = false;
  bool _saving = false;
  String? _uploadedImage;

  final _name = TextEditingController();
  final _pseudonym = TextEditingController();
  final _phone = TextEditingController();

  bool _initialized = false;

  static const query = """
    query Me(\$accessToken: String) {
      me(accessToken: \$accessToken) {
        id
        name
        username
        pseudonym
        email
        number
        picture
        stripe_id
        subscriptionId
      }
    }
  """;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _name.dispose();
    _pseudonym.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _initControllers(UserModel user) {
    if (_initialized) return;
    _name.text = user.name ?? user.username ?? '';
    _pseudonym.text = user.pseudonym ?? '';
    _phone.text = user.number ?? '';
    _initialized = true;
  }

  Future<void> _updateUser(UserModel user, VoidCallback? refetch) async {
    setState(() => _saving = true);

    final repo = ProfileRepository(GraphQLProvider.of(context).value);

    final success = await repo.updateUser({
      'id': user.id,
      'username': _name.text.trim(),
      'pseudonym': _pseudonym.text.trim(),
      'number': _phone.text.trim(),
      'picture': _uploadedImage ?? user.picture,
    });

    if (success) {
    //  if (refetch != null) await refetch();
      setState(() => _editMode = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Profile updated successfully"),
            backgroundColor: Color(0xFF01C25F)),
      );
    }

    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Query(
      options: QueryOptions(
        document: gql(query),
        fetchPolicy: FetchPolicy.networkOnly,
      ),
      builder: (result, {refetch, fetchMore}) {
        if (result.isLoading && result.data == null) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator(color: AppColors.primaryPurple)));
        }

        if (result.hasException) {
          return Scaffold(
            body: Center(child: Text("Error: ${result.exception.toString()}")),
          );
        }

        final user = UserModel.fromJson(result.data!['me']);
        _initControllers(user);

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          body: Stack(
            children: [
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // --- Premium Header ---
                  SliverAppBar(
                    expandedHeight: 240,
                    pinned: true,
                    stretch: true,
                    backgroundColor: AppColors.primaryPurple,
                    elevation: 0,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    actions: [
                      if (!_editMode)
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: Colors.white),
                          onPressed: () => setState(() => _editMode = true),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: TextButton(
                            onPressed: _saving ? null : () => _updateUser(user, refetch),
                            child: _saving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text("Save", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      stretchModes: const [StretchMode.zoomBackground],
                      centerTitle: true,
                      titlePadding: const EdgeInsets.only(bottom: 22, left: 40, right: 40),
                      title: Text(
                        _editMode ? "Edit Profile" : "Profile",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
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
                                colors: [AppColors.primaryPurple, Color(0xFF6A1B9A)],
                              ),
                            ),
                          ),
                          // Decorative circles
                          Positioned(
                            top: -40,
                            right: -50,
                            child: CircleAvatar(
                              radius: 75,
                              backgroundColor: Colors.white.withOpacity(0.05),
                            ),
                          ),
                          Positioned(
                            bottom: 60,
                            child: _buildHeaderContent(user),
                          ),
                          // Curved Bottom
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

                  // --- Content ---
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                      child: Column(
                        children: [
                          _buildAnimatedItem(
                            index: 1,
                            child: _buildSectionCard(
                              title: "PERSONAL INFORMATION",
                              icon: Icons.person_outline,
                              child: PersonalInfoSection(
                                editMode: _editMode,
                                nameController: _name,
                                pseudonymController: _pseudonym,
                                phoneController: _phone,
                                email: user.email ?? '',
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (_editMode)
                            _buildAnimatedItem(
                              index: 2,
                              child: _buildSectionCard(
                                title: "SECURITY",
                                icon: Icons.lock_outline,
                                child: const PasswordSection(),
                              ),
                            ),
                          if (!_editMode) ...[
                            _buildAnimatedItem(
                              index: 2,
                              child: _buildInfoRow("Email Address", user.email ?? 'N/A', Icons.email_outlined),
                            ),
                            const SizedBox(height: 12),
                            _buildAnimatedItem(
                              index: 3,
                              child: _buildInfoRow("Phone Number", user.number ?? 'N/A', Icons.phone_outlined),
                            ),
                            const SizedBox(height: 12),
                            _buildAnimatedItem(
                              index: 4,
                              child: _buildInfoRow("Pseudonym", user.pseudonym ?? 'N/A', Icons.badge_outlined),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              PremiumLoadingOverlay(
                isVisible: result.isLoading || _saving,
                message: _saving ? "Saving changes..." : "Syncing profile...",
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderContent(UserModel user) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ProfileHeader(
          user: user,
          editMode: _editMode,
          onImageSelected: (File file) async {
            final service = ProfileImageService();
            final url = await service.uploadImage(file, user.id!);
            if (url != null) {
              setState(() => _uploadedImage = url);
            }
          },
        ),
      ],
    );
  }

  Widget _buildSectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primaryPurple),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF64748B),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryPurple),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
              ],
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
        final start = 0.1 + (index * 0.1);
        final end = start + 0.6;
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

