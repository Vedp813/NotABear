import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/saved_tables_screens.dart';
import 'screens/payments_screen.dart';
import 'widgets/top_nav_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selectedIndex = 0;

  void _onTabSelected(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  Widget _getBody() {
    switch (selectedIndex) {
      case 0:
        return const HomeScreen();
      case 1:
        return const SavedTablesScreen();
      case 2:
        return const PaymentsScreen();
      default:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: TopNavBar(
        selectedIndex: selectedIndex,
        onTabSelected: _onTabSelected,
      ),
      body: _getBody(),
    );
  }
}
