import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import 'profile_menu.dart';
import '../provider/auth_provider.dart';
import 'package:provider/provider.dart';
import '../main.dart' show RootRouterDelegate;

class TopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final int selectedIndex;
  final void Function(int)? onTabSelected;
  const TopNavBar({super.key, required this.selectedIndex, this.onTabSelected});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = (context.watch<AuthProviderSignIn>().idToken?.isNotEmpty ?? false);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        return AppBar(
          backgroundColor: AppColors.cardBackground,
          elevation: isMobile ? 1 : 0,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: InkWell(
                  onTap: () {
                  // Prefer the provided tab callback so the app uses a single
                  // navigation source. Otherwise fall back to router delegate
                  // or Navigator push so clicks always go to home.
                  if (onTabSelected != null) {
                    onTabSelected!(0);
                    return;
                  }
                  final rd = Router.of(context).routerDelegate;
                  if (rd is RootRouterDelegate) {
                    rd.goHome();
                  } else {
                    Navigator.of(context).pushNamed('/');
                  }
                },
                // remove splash/hover highlight
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Row(
                  children: [
                    Image.asset(
                      'assets/Logo.png',
                      width: isMobile ? 44 : 56,
                      height: isMobile ? 44 : 56,
                    ),
                    SizedBox(width: isMobile ? 8 : AppSpacing.sm),
                    Text(
                      'Notabear',
                      style: isMobile
                          ? AppTextStyles.heading3.copyWith(
                              fontSize: 16,
                              color: AppColors.accent,
                            )
                          : AppTextStyles.heading2.copyWith(color: AppColors.accent),
                    ),
                  ],
                ),
                )),
              const Spacer(),
              if (!isMobile) ...[
                _NavTabUnderline(
                  label: 'Home',
                  selected: selectedIndex == 0,
                  onTap: () {
                    if (selectedIndex != 0 && onTabSelected != null) {
                      onTabSelected!(0);
                    }
                  },
                ),
                _NavTabUnderline(
                  label: 'Screens',
                  selected: selectedIndex == 1,
                  onTap: () {
                    if (selectedIndex != 1 && onTabSelected != null) {
                      onTabSelected!(1);
                    }
                  },
                ),
                // Removed: Signals discontinued (trade-idea service storage gone)
                // _NavTabUnderline(
                  // label: 'Signals',
                  // selected: selectedIndex == 2,
                  // onTap: () {
                    // if (selectedIndex != 2 && onTabSelected != null) {
                      // onTabSelected!(2);
                    // }
                  // },
                // ),
                // Removed: News tab discontinued
                // _NavTabUnderline(
                  // label: 'News',
                  // selected: selectedIndex == 3,
                  // onTap: () {
                    // if (selectedIndex != 3 && onTabSelected != null) {
                      // onTabSelected!(3);
                    // }
                  // },
                // ),
                // Removed: payments discontinued (Razorpay gone)
                // _NavTabUnderline(
                  // label: 'Payments',
                  // selected: selectedIndex == 4,
                  // onTap: () {
                    // if (selectedIndex != 4 && onTabSelected != null) {
                      // onTabSelected!(4);
                    // }
                  // },
                // ),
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
                              // Removed: Signals discontinued (trade-idea service storage gone)
                              // ListTile(
                                // leading: const Icon(
                                  // Icons.school,
                                  // color: Colors.white,
                                // ),
                                // title: const Text('Signals'),
                                // onTap: () {
                                  // Navigator.pop(context);
                                  // if (selectedIndex != 2 &&
                                      // onTabSelected != null) {
                                    // onTabSelected!(2);
                                  // }
                                // },
                              // ),
                              // Removed: News tab discontinued
                              // ListTile(
                                // leading: const Icon(
                                  // Icons.article,
                                  // color: Colors.white,
                                // ),
                                // title: const Text('News'),
                                // onTap: () {
                                  // Navigator.pop(context);
                                  // if (selectedIndex != 3 &&
                                      // onTabSelected != null) {
                                    // onTabSelected!(3);
                                  // }
                                // },
                              // ),
                              // Removed: payments discontinued (Razorpay gone)
                              // ListTile(
                                // leading: const Icon(
                                  // Icons.payment,
                                  // color: Colors.white,
                                // ),
                                // title: const Text('Payments'),
                                // onTap: () {
                                  // Navigator.pop(context);
                                  // if (selectedIndex != 4 &&
                                      // onTabSelected != null) {
                                    // onTabSelected!(4);
                                  // }
                                // },
                              // ),
                              
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              if (isLoggedIn)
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
                            content: Text('Successfully signed out', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
                            backgroundColor: Colors.green,
                          ),
                        );
                        // Navigation is now handled by RouterDelegate via Provider state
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
                )
              else
                TextButton.icon(
                  onPressed: () {
                    final rd = Router.of(context).routerDelegate;
                    if (rd is RootRouterDelegate) {
                      rd.goLogin();
                    } else {
                      Navigator.of(context).pushNamed('/login');
                    }
                  },
                  icon: const Icon(Icons.login, color: Colors.white),
                  label: const Text('Login', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: AppColors.cardBackground.withOpacity(0.6),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Colors.white24)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// Custom widget for nav tab with underline

class _NavTabUnderline extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavTabUnderline({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_NavTabUnderline> createState() => _NavTabUnderlineState();
}

class _NavTabUnderlineState extends State<_NavTabUnderline> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool showBg = widget.selected || _isHovered;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: showBg
              ? AppColors.cardBackground.withOpacity(0.7)
              : Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: widget.selected ? Colors.white : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: GestureDetector(
            onTap: widget.onTap,
            child: Text(
              widget.label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: (widget.selected || _isHovered)
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
