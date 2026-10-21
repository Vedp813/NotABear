import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/main_layout.dart';
import 'Home/home_screen.dart';
// Defer heavy feature pages so they don't inflate first-load JS size
import 'SavedTable/saved_tables_screens.dart' deferred as saved_tables;
// Removed: payments discontinued (Razorpay gone)
// import 'payments_screen.dart' deferred as payments;
// Removed: Signals discontinued (trade-idea service storage gone)
// import 'Signals/signals.dart' deferred as signals;
// Removed: payments discontinued (Razorpay gone)
// import 'order_history_screen.dart' deferred as order_history;
import 'legal_support_screen.dart' deferred as legal_support;
// Removed: News tab discontinued
// import 'News/News_screen.dart';

class MainPage extends StatefulWidget {
  final int initialIndex;
  const MainPage({super.key, this.initialIndex = 0});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late int selectedIndex;
  bool _savedLoaded = false;
  // Removed: Signals discontinued (trade-idea service storage gone)
  // bool _signalsLoaded = false;
  // Removed: payments discontinued (Razorpay gone)
  // bool _paymentsLoaded = false;
  // bool _orderLoaded = false;
  bool _legalLoaded = false;

  Future<void> _maybeLoadFor(int index) async {
    switch (index) {
      case 1:
        if (!_savedLoaded) {
          await saved_tables.loadLibrary();
          if (mounted) setState(() => _savedLoaded = true);
        }
        break;
      // Removed: Signals discontinued (trade-idea service storage gone)
      // case 2:
        // if (!_signalsLoaded) {
          // await signals.loadLibrary();
          // if (mounted) setState(() => _signalsLoaded = true);
        // }
        // break;
      // Removed: News tab discontinued
      // case 3:
        // // Backtesting placeholder - no deferred loading required.
        // break;
      // Removed: payments discontinued (Razorpay gone)
      // case 4:
        // if (!_paymentsLoaded) {
          // await payments.loadLibrary();
          // if (mounted) setState(() => _paymentsLoaded = true);
        // }
        // break;
      // case 5:
        // if (!_orderLoaded) {
          // await order_history.loadLibrary();
          // if (mounted) setState(() => _orderLoaded = true);
        // }
        // break;
      case 6:
        if (!_legalLoaded) {
          await legal_support.loadLibrary();
          if (mounted) setState(() => _legalLoaded = true);
        }
        break;
    }
  }

  Widget getPage(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
  if (_savedLoaded) return saved_tables.SavedTablesScreen();
        return _DeferredPlaceholder(onInit: () => _maybeLoadFor(1));
      // Removed: Signals discontinued (trade-idea service storage gone)
      // case 2:
  // if (_signalsLoaded) return signals.SignalsScreen();
        // return _DeferredPlaceholder(onInit: () => _maybeLoadFor(2));
      // Removed: News tab discontinued
      // case 3:
        // return const NewsScreen();
      // Removed: payments discontinued (Razorpay gone)
      // case 4:
  // if (_paymentsLoaded) return payments.PaymentsScreen();
        // return _DeferredPlaceholder(onInit: () => _maybeLoadFor(4));
      // case 5:
  // if (_orderLoaded) return order_history.OrderHistoryScreen();
        // return _DeferredPlaceholder(onInit: () => _maybeLoadFor(5));
      case 6:
  if (_legalLoaded) return legal_support.LegalSupportScreen();
        return _DeferredPlaceholder(onInit: () => _maybeLoadFor(6));
      default:
        return const HomeScreen();
    }
  }

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
    // If app opens directly on a deferred tab, start loading that module.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeLoadFor(selectedIndex);
    });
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
        // Kick off deferred module loading
        _maybeLoadFor(index);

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
            // Removed: Signals discontinued (trade-idea service storage gone)
            // case 2:
              // rd.goSignals();
              // break;
            // Removed: News tab discontinued
            // case 3:
              // rd.goNews();
              // break;
            // Removed: payments discontinued (Razorpay gone)
            // case 4:
              // rd.goPayments();
              // break;
            // case 5:
              // rd.goOrderHistory();
              // break;
            case 6:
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

/// Lightweight placeholder shown while a deferred feature library is being loaded.
class _DeferredPlaceholder extends StatefulWidget {
  final Future<void> Function() onInit;
  const _DeferredPlaceholder({required this.onInit});

  @override
  State<_DeferredPlaceholder> createState() => _DeferredPlaceholderState();
}

class _DeferredPlaceholderState extends State<_DeferredPlaceholder> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
    );
  }
}
