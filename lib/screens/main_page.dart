import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/main_layout.dart';
import 'Home/home_screen.dart';
import 'SavedTable/saved_tables_screens.dart';
import 'payments_screen.dart';
import 'Signals/signals.dart';
import 'order_history_screen.dart';
import 'legal_support_screen.dart';

class MainPage extends StatefulWidget {
  final int initialIndex;
  const MainPage({super.key, this.initialIndex = 0});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late int selectedIndex;

  Widget getPage(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const SavedTablesScreen();
      case 2:
        return const SignalsScreen();
      case 3:
        return const PaymentsScreen();
      case 4:
        return const OrderHistoryScreen();
      case 5:
        return const LegalSupportScreen();
      default:
        return const HomeScreen();
    }
  }

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      selectedIndex: selectedIndex,
      onTabSelected: (int index) {
        // Update local selection for immediate UI response
        setState(() {
          selectedIndex = index;
        });

        // If we have the RootRouterDelegate available, use it so the
        // browser URL is updated and navigation is centralized.
        final rd = Router.of(context).routerDelegate;
        if (rd is RootRouterDelegate) {
          switch (index) {
            case 0:
              rd.goHome();
              break;
            case 1:
              rd.goToScreens();
              break;
            case 2:
              rd.goSignals();
              break;
            case 3:
              rd.goPayments();
              break;
            case 4:
              rd.goOrderHistory();
              break;
            case 5:
              rd.goLegalSupport();
              break;
            default:
              rd.goHome();
          }
        }
      },
      child: getPage(selectedIndex),
    );
  }
}
