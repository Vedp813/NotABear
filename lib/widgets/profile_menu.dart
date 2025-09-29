import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';
import '../constants/app_theme.dart';
import '../screens/order_history_screen.dart';
import '../screens/legal_support_screen.dart';
import '../services/profile_image_cache.dart';

class ProfileMenu extends StatelessWidget {
  final VoidCallback onLogout;

  const ProfileMenu({super.key, required this.onLogout});

  Future<Widget> _buildProfileImage(AuthProviderSignIn authProvider, [String? fallbackInitial]) async {
    final photoUrl = authProvider.photoUrl;
    final name = authProvider.displayName ?? fallbackInitial ?? 'U';
    if (photoUrl == null) {
      return CircleAvatar(
        radius: 18,
        backgroundColor: Colors.white,
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'U',
          style: TextStyle(
            color: Colors.blueGrey[800],
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      );
    }
    final cached = ProfileImageCache.get(photoUrl);
    if (cached != null) {
      return CircleAvatar(
        radius: 18,
        backgroundColor: Colors.white,
        backgroundImage: MemoryImage(cached),
      );
    }
    final bytes = await authProvider.getProfileImageBytes();
    if (bytes != null) {
      return CircleAvatar(
        radius: 18,
        backgroundColor: Colors.white,
        backgroundImage: MemoryImage(bytes),
      );
    }
    // fallback: show initial
    return CircleAvatar(
      radius: 18,
      backgroundColor: Colors.white,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : 'U',
        style: TextStyle(
          color: Colors.blueGrey[800],
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProviderSignIn>();
    final String fullName = authProvider.displayName ?? 'User';
    final String firstName = fullName.split(' ').first;
    final String email = authProvider.email ?? 'No email';
    final int credits = authProvider.credits;
    final premiumExpiry = authProvider.premiumExpiryDate;
    String premiumText = '';
    bool isPremiumActive = false;
    String creditsDisplay = credits.toString();
    if (premiumExpiry != null) {
      isPremiumActive = premiumExpiry.isAfter(DateTime.now());
      if (isPremiumActive) {
        premiumText =
            'Premium expires: ' +
            '${premiumExpiry.year}-${premiumExpiry.month.toString().padLeft(2, '0')}-${premiumExpiry.day.toString().padLeft(2, '0')}';
        creditsDisplay = '∞';
      } else {
        premiumText = '';
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Check if we're in mobile view by getting screen width
        final screenWidth = MediaQuery.of(context).size.width;
        final isMobile = screenWidth < 600;

        return PopupMenuButton<int>(
          tooltip: 'User Menu',
          offset: const Offset(0, 40),
          itemBuilder: (context) => [
            PopupMenuItem<int>(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      FutureBuilder<Widget>(
                        future: _buildProfileImage(authProvider),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                            return snapshot.data!;
                          }
                          return CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.white,
                            child: authProvider.photoUrl == null
                                ? Text(
                                    fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U',
                                    style: TextStyle(
                                      color: Colors.blueGrey[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  )
                                : null,
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fullName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Credits: $creditsDisplay',
                              style: const TextStyle(
                                color: AppColors.accent,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (premiumText.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                premiumText,
                                style: const TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
            PopupMenuItem<int>(
              value: 0,
              child: Row(
                children: [
                  const Icon(Icons.history, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text(
                    'Order History',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            PopupMenuItem<int>(
              value: 2,
              child: Row(
                children: [
                  const Icon(Icons.gavel, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text(
                    'Legal & Support',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            PopupMenuItem<int>(
              value: 1,
              child: Row(
                children: [
                  const Icon(Icons.logout, color: Colors.red),
                  const SizedBox(width: 8),
                  const Text('Sign Out', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 0) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const OrderHistoryScreen(),
                ),
              );
            } else if (value == 1) {
              onLogout();
            } else if (value == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LegalSupportScreen(),
                ),
              );
            }
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FutureBuilder<Widget>(
                future: _buildProfileImage(authProvider, firstName),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                    return snapshot.data!;
                  }
                  return CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white,
                    child: authProvider.photoUrl == null
                        ? Text(
                            firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U',
                            style: TextStyle(
                              color: Colors.blueGrey[800],
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          )
                        : null,
                  );
                },
              ),
              // Only show name and dropdown arrow on desktop
              if (!isMobile) ...[
                const SizedBox(width: 8),
                Text(
                  firstName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.white),
              ],
            ],
          ),
        );
      },
    );
  }
}
