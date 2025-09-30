import 'package:flutter/material.dart';
import '../widgets/top_nav_bar.dart';
import '../screens/Home/home_screen.dart';

class MainLayout extends StatelessWidget {
  final int selectedIndex;
  final Widget child;
  final void Function(int)? onTabSelected;
  const MainLayout({
    super.key,
    required this.child,
    this.selectedIndex = 0,
    this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopNavBar(
        selectedIndex: selectedIndex,
        onTabSelected: onTabSelected,
      ),
      body: child,
      backgroundColor: Colors.black,
    );
  }
}
