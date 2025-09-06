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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        return AppBar(
          backgroundColor: AppColors.cardBackground,
          elevation: isMobile ? 1 : 0,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              Image.asset(
                'assets/Logo.png',
                width: isMobile ? 28 : 32,
                height: isMobile ? 28 : 32,
              ),
              SizedBox(width: isMobile ? 8 : AppSpacing.sm),
              RichText(
                text: TextSpan(
                  style: isMobile
                      ? AppTextStyles.heading3.copyWith(fontSize: 16)
                      : AppTextStyles.heading2,
                  children: [
                    TextSpan(
                      text: 'DalalStreet',
                      style: TextStyle(color: AppColors.accent),
                    ),
                    TextSpan(
                      text: '.ai',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (!isMobile) ...[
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
                const SizedBox(width: 16),
              ] else ...[
                // Mobile: Hamburger menu
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white, size: 24),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                        ),
                        builder: (context) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: const Icon(
                                  Icons.home,
                                  color: Colors.white,
                                ),
                                title: const Text('Home'),
                                onTap: () {
                                  Navigator.pop(context);
                                  if (selectedIndex != 0 &&
                                      onTabSelected != null) {
                                    onTabSelected!(0);
                                  }
                                },
                              ),
                              ListTile(
                                leading: const Icon(
                                  Icons.table_chart,
                                  color: Colors.white,
                                ),
                                title: const Text('Screens'),
                                onTap: () {
                                  Navigator.pop(context);
                                  if (selectedIndex != 1 &&
                                      onTabSelected != null) {
                                    onTabSelected!(1);
                                  }
                                },
                              ),
                              ListTile(
                                leading: const Icon(
                                  Icons.payment,
                                  color: Colors.white,
                                ),
                                title: const Text('Payments'),
                                onTap: () {
                                  Navigator.pop(context);
                                  if (selectedIndex != 2 &&
                                      onTabSelected != null) {
                                    onTabSelected!(2);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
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
      },
    );
  }
}
