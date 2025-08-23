import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';

class ProfileMenu extends StatelessWidget {
  final VoidCallback onLogout;
  final VoidCallback onViewProfile;

  const ProfileMenu({
    super.key,
    required this.onLogout,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProviderSignIn>();

    // Get first name from display name
    String getFirstName() {
      final displayName = authProvider.displayName;
      if (displayName == null || displayName.isEmpty) return 'User';
      return displayName.split(' ').first;
    }

    // Get initials for avatar
    String getInitials() {
      final displayName = authProvider.displayName;
      if (displayName == null || displayName.isEmpty) return 'U';
      final names = displayName.split(' ');
      if (names.length >= 2) {
        return '${names.first[0]}${names.last[0]}'.toUpperCase();
      }
      return names.first[0].toUpperCase();
    }

    return PopupMenuButton<String>(
      tooltip: "User Menu",
      offset: const Offset(0, 35), // Only move popup menu lower
      onSelected: (value) {
        if (value == 'logout') {
          onLogout();
        } else if (value == 'profile') {
          onViewProfile();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.account_circle, color: Colors.blueGrey[600]),
              const SizedBox(width: 8),
              const Text('View Profile'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, color: Colors.red[600]),
              const SizedBox(width: 8),
              Text('Sign Out', style: TextStyle(color: Colors.red[600])),
            ],
          ),
        ),
      ],
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            backgroundImage: authProvider.photoUrl != null
                ? NetworkImage(authProvider.photoUrl!)
                : null,
            child: authProvider.photoUrl == null
                ? Text(
                    getInitials(),
                    style: TextStyle(
                      color: Colors.blueGrey[800],
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = MediaQuery.of(context).size.width;
              return screenWidth < 600
                  ? const SizedBox.shrink()
                  : Text(
                      'Hi, ${getFirstName()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    );
            },
          ),
          const Icon(Icons.arrow_drop_down, color: Colors.white),
        ],
      ),
    );
  }
}
