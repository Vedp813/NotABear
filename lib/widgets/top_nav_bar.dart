import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import 'profile_menu.dart';
import '../provider/auth_provider.dart';
import 'package:provider/provider.dart';

class TopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final int selectedIndex;
  final void Function(int)? onTabSelected;
  const TopNavBar({super.key, required this.selectedIndex, this.onTabSelected});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.cardBackground,
      elevation: 0,
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
            ),
            child: const Icon(
              Icons.show_chart,
              color: AppColors.darkBackground,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Text("Stock Screener", style: AppTextStyles.heading2),
          const Spacer(),
          TextButton(
            onPressed: () {
              if (selectedIndex != 0 && onTabSelected != null) {
                onTabSelected!(0);
              }
            },
            child: const Text(
              'Home',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
          TextButton(
            onPressed: () {
              if (selectedIndex != 1 && onTabSelected != null) {
                onTabSelected!(1);
              }
            },
            child: const Text(
              'Screens',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
          TextButton(
            onPressed: () {
              if (selectedIndex != 2 && onTabSelected != null) {
                onTabSelected!(2);
              }
            },
            child: const Text(
              'Payments',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
          const SizedBox(width: 24),
          ProfileMenu(
            onLogout: () async {
              final authProvider = Provider.of<AuthProviderSignIn>(
                context,
                listen: false,
              );
              final bool? shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red[600]),
                      const SizedBox(width: 8),
                      const Text('Confirm Logout'),
                    ],
                  ),
                  content: const Text('Are you sure you want to sign out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton.icon(
                      onPressed: () => Navigator.pop(context, true),
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign Out'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red[600],
                      ),
                    ),
                  ],
                ),
              );
              if (shouldLogout == true) {
                try {
                  await authProvider.signOut();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Successfully signed out'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.of(context).pushReplacementNamed('/');
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error signing out: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
