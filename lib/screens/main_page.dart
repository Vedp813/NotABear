import 'package:flutter/material.dart';
import '../widgets/main_layout.dart';
import 'Home/home_screen.dart';
import 'SavedTable/saved_tables_screens.dart';
import 'payments_screen.dart';
import 'TradeIdeas/trade_ideas_screen.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;

  Widget getPage(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const SavedTablesScreen();
      case 2:
        return const PaymentsScreen();
      case 3:
        return const TradeIdeasScreen();
      default:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      selectedIndex: selectedIndex,
      onTabSelected: (int index) {
        setState(() {
          selectedIndex = index;
        });
      },
      child: getPage(selectedIndex),
    );
  }
}
