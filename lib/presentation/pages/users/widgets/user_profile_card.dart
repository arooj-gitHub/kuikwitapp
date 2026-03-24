import 'package:flutter/material.dart';
import '../../../../domain/entities/app_user.dart';

class UserProfileCard extends StatelessWidget {
  final AppUser user;
  final String roleName;

  const UserProfileCard({
    super.key,
    required this.user,
    required this.roleName,
  });

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF4D1277).withOpacity(0.1),
            const Color(0xFF6B2C91).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E9F0), width: 1),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: const Color(0xFF4D1277),
            backgroundImage: user.picture != null
                ? NetworkImage(user.picture!)
                : null,
            child: user.picture == null
                ? Text(
                    _getInitials(user.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            user.username.isNotEmpty ? user.username : user.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF4D1277),
                  Color(0xFF6B2C91),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              roleName.toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 20),
          _ContactInfoRow(
            icon: Icons.phone,
            text: user.number ?? '03023030204',
          ),
          const SizedBox(height: 8),
          _ContactInfoRow(
            icon: Icons.email,
            text: user.email,
            isEmail: true,
          ),
        ],
      ),
    );
  }
}

class _ContactInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isEmail;

  const _ContactInfoRow({
    required this.icon,
    required this.text,
    this.isEmail = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 18,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: isEmail ? const Color(0xFF4D1277) : Colors.grey[700],
            fontWeight: isEmail ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
