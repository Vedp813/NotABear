// Removed: Signals discontinued (trade-idea service storage gone). Kept commented for reference.
// import 'package:flutter/material.dart';
// import '../../constants/app_theme.dart';
// import '../../services/trade_service.dart';
// import 'signals_details.dart';
// // No longer need the RootRouterDelegate here; signals use Navigator push to open details.
// import 'dart:typed_data';
// import 'dart:convert';
// import 'dart:ui' as ui;
// import 'package:provider/provider.dart';
// import '../../provider/auth_provider.dart';
// // Unused since payments tab removed
// // import '../../widgets/main_layout.dart';
// import '../../main.dart';
// import '../../src/analytics.dart';
//
// class SignalsScreen extends StatefulWidget {
//   const SignalsScreen({super.key});
//
//   @override
//   State<SignalsScreen> createState() => _SignalsScreenState();
// }
//
// class _SignalsScreenState extends State<SignalsScreen>
//     with SingleTickerProviderStateMixin {
//   final _svc = TradeService();
//
//   // Check if premium is expired with enhanced logic
//   bool _isPremiumExpired(BuildContext context) {
//     final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
//     final expiryDate = auth.premiumExpiryDate;
//
//     // If no expiry date exists, the user has never had premium
//     if (expiryDate == null) {
//       return true;
//     }
//
//     // Check if current date is past the expiry date
//     final now = DateTime.now();
//     return now.isAfter(expiryDate);
//   }
//
//   // Show recharge dialog when premium is expired
//   void _showRechargeDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       barrierDismissible: false, // User must choose an option
//       builder: (_) => AlertDialog(
//         title: const Text(
//           'Premium Access Required',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.lock_outline,
//               size: 48,
//               color: Theme.of(context).colorScheme.primary,
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Your premium subscription has expired.',
//               style: TextStyle(fontWeight: FontWeight.w500),
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               // 'To view trade details and access all premium features, please renew your subscription.',
//               'Access to trade details has expired.',
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               // Show a snackbar to remind the user they need to recharge
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('Premium required to view trade details'),
//                   duration: Duration(seconds: 3),
//                   behavior: SnackBarBehavior.floating,
//                 ),
//               );
//             },
//             // child: const Text('Later')
//             child: const Text('OK')
//           ),
//           // Removed: payments discontinued (Razorpay gone)
//           // FilledButton(
//             // onPressed: () { 
//               // // Close dialog first
//               // Navigator.pop(context);
//
//               // // Then immediately go to payments tab
//               // _goPaymentsTab(); 
//             // },
//             // style: FilledButton.styleFrom(
//               // backgroundColor: AppColors.accent,
//             // ),
//             // child: const Text('Renew Premium')
//           // ),
//         ],
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         backgroundColor: AppColors.cardBackground,
//       ),
//     );
//   }
//
//   // Reusable method to build premium required message
//   Widget _buildPremiumRequiredMessage(String contentType) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Icons.lock_outline,
//             size: 60,
//             color: AppColors.accent.withOpacity(0.7),
//           ),
//           const SizedBox(height: 24),
//           const Text(
//             'Premium Required',
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 12),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 40),
//             child: Text(
//               // 'Renew your premium subscription to view $contentType',
//               'Access to $contentType has expired.',
//               textAlign: TextAlign.center,
//               style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16),
//             ),
//           ),
//           // Removed: payments discontinued (Razorpay gone)
//           // const SizedBox(height: 24),
//           // FilledButton.icon(
//             // onPressed: () => _goPaymentsTab(),
//             // icon: const Icon(Icons.monetization_on_outlined),
//             // style: FilledButton.styleFrom(
//               // backgroundColor: Colors.green,
//               // padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//             // ),
//             // label: const Text('Renew Premium', style: TextStyle(fontSize: 16)),
//           // )
//         ],
//       ),
//     );
//   }
//
//   // Removed: payments discontinued (Razorpay gone)
//   // // Navigate to payments tab
//   // void _goPaymentsTab() {
//     // // Find the MainLayout ancestor and switch to the payments tab (index 3)
//     // final mainLayout = context.findAncestorWidgetOfExactType<MainLayout>();
//     // if (mainLayout?.onTabSelected != null) {
//       // // Direct navigation to the payments tab (index 3)
//       // mainLayout!.onTabSelected!(4);
//
//       // // Refresh user info after a delay to check if premium status changed
//       // Future.delayed(const Duration(milliseconds: 500), () {
//         // if (!mounted) return;
//
//         // final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
//         // auth.fetchUserInfoAndPreferredColumns(baseUrl: 'https://tradeideaservice-production.up.railway.app').then((_) {
//           // // Check if premium is now active and refresh if needed
//           // if (!_isPremiumExpired(context)) {
//             // _fetchActive();
//             // _fetchInactive();
//           // }
//         // });
//       // });
//     // } else {
//       // // Fallback if MainLayout isn't found
//       // ScaffoldMessenger.of(context).showSnackBar(
//         // const SnackBar(
//           // content: Text('Please navigate to Payments to recharge your account'),
//           // duration: Duration(seconds: 5),
//         // ),
//       // );
//     // }
//   // }
//
//   // Method to check error response for needing to recharge
//   bool _needsRecharge(Object e) {
//     try {
//       final s = e.toString();
//       final m = RegExp(r'\{.*\}').firstMatch(s);
//       if (m != null) {
//         final j = jsonDecode(m.group(0)!);
//         final d = j['detail'];
//         if (d is Map && d['action_type'] == 'recharge_credits') return true;
//       }
//       return s.contains('action_type') && s.contains('recharge_credits');
//     } catch (_) {
//       return false;
//     }
//   }
//
//   late TabController _tab;
//   final _pageController = PageController();
//   int _page = 1;
//   final int _limit = 10;
//   int _totalPages = 1;
//   int _totalTrades = 0;
//
//   bool _loading = false;
//   String? _error;
//   List<Map<String, dynamic>> _active = [];
//
//   List<Map<String, dynamic>> _inactive = [];
//   bool _inactiveLoading = false;
//   String? _inactiveError;
//   int _inactivePage = 1;
//   int _inactiveTotalPages = 1;
//   int _inactiveTotalTrades = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     _tab = TabController(length: 2, vsync: this);
//     // Defer fetching until after first frame; if user is not logged in,
//     // skip network calls so we don't show auth error snackbars.
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
//       final loggedIn = (auth.idToken ?? '').isNotEmpty;
//       if (loggedIn) {
//         _fetchActive();
//         _fetchInactive();
//       }
//       // Analytics: signals page visited
//       try {
//         AppAnalytics.logSignalsPageVisited();
//       } catch (_) {}
//     });
//     // Listen for auth changes so we can trigger fetch when a token becomes
//     // available after login/refresh (avoids race where the page loads before
//     // AuthProvider has set idToken).
//     final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
//     auth.addListener(_onAuthChanged);
//   }
//
//   void _onAuthChanged() {
//     if (!mounted) return;
//     final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
//     final loggedIn = (auth.idToken ?? '').isNotEmpty;
//     if (loggedIn) {
//       // Only fetch if we don't already have items (avoid duplicate reloads)
//       if (_active.isEmpty) _fetchActive();
//       if (_inactive.isEmpty) _fetchInactive();
//     }
//   }
//
//   Future<void> _fetchActive() async {
//     if (!mounted) return;
//     final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
//     if ((auth.idToken ?? '').isEmpty) {
//       // Anonymous: do not call backend; leave lists empty to show overlay.
//       setState(() { _loading = false; _error = null; _active = []; _totalPages = 1; _totalTrades = 0; });
//       return;
//     }
//     setState(() { _loading = true; _error = null; });
//     try {
//       final rows = await _svc.fetchTrades(
//         context: context,
//         active: true,
//         page: _page,
//         limit: _limit,
//       );
//       if (!mounted) return;
//       setState(() {
//         _active = rows;
//         // If your API returns total count, set _totalTrades and _totalPages accordingly
//         // For now, estimate total pages by checking if we got a full page
//         if (rows.length < _limit && _page == 1) {
//           _totalTrades = rows.length;
//           _totalPages = 1;
//         } else {
//           // If you have total count, use it here
//           _totalTrades = (_page - 1) * _limit + rows.length;
//           _totalPages = rows.length < _limit ? _page : _page + 1;
//         }
//       });
//     } catch (e) {
//       if (_needsRecharge(e)) {
//         if (mounted) {
//           // For recharge errors, set active to empty to show premium required message
//           setState(() {
//             _active = [];
//             _error = null; // Clear any error to show premium message
//           });
//
//           // Only show the dialog if we're not already showing the premium required message
//           if (_page == 1) {
//             _showRechargeDialog(context);
//           }
//         }
//       } else {
//         if (!mounted) return;
//         setState(() => _error = e.toString());
//       }
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }
//
//   Future<void> _fetchInactive() async {
//     if (!mounted) return;
//     final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
//     if ((auth.idToken ?? '').isEmpty) {
//       setState(() { _inactiveLoading = false; _inactiveError = null; _inactive = []; _inactiveTotalPages = 1; _inactiveTotalTrades = 0; });
//       return;
//     }
//     setState(() { _inactiveLoading = true; _inactiveError = null; });
//     try {
//       final rows = await _svc.fetchTrades(
//         context: context,
//         active: false,
//         page: _inactivePage,
//         limit: _limit,
//       );
//       if (!mounted) return;
//       setState(() {
//         _inactive = rows;
//         // Calculate total trades and pages for inactive just like active
//         if (rows.length < _limit && _inactivePage == 1) {
//           _inactiveTotalTrades = rows.length;
//           _inactiveTotalPages = 1;
//         } else {
//           _inactiveTotalTrades = (_inactivePage - 1) * _limit + rows.length;
//           _inactiveTotalPages = rows.length < _limit ? _inactivePage : _inactivePage + 1;
//         }
//       });
//     } catch (e) {
//       if (_needsRecharge(e)) {
//         if (mounted) {
//           // For recharge errors, set inactive to empty to show premium required message
//           setState(() {
//             _inactive = [];
//             _inactiveError = null; // Clear any error to show premium message
//           });
//         }
//       } else {
//         if (!mounted) return;
//         setState(() => _inactiveError = e.toString());
//       }
//     } finally {
//       if (mounted) setState(() => _inactiveLoading = false);
//     }
//   }
//
//   void _nextPage() {
//     setState(() => _page = _page + 1);
//     _fetchActive();
//     _pageController.jumpToPage(0);
//   }
//
//   void _prevPage() {
//     if (_page == 1) return;
//     setState(() => _page = _page - 1);
//     _fetchActive();
//     _pageController.jumpToPage(0);
//   }
//
//   void _inactiveNextPage() {
//     setState(() => _inactivePage = _inactivePage + 1);
//     _fetchInactive();
//     _pageController.jumpToPage(0);
//   }
//
//   void _inactivePrevPage() {
//     if (_inactivePage == 1) return;
//     setState(() => _inactivePage = _inactivePage - 1);
//     _fetchInactive();
//     _pageController.jumpToPage(0);
//   }
//
//   @override
//   void dispose() {
//     final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
//     try { auth.removeListener(_onAuthChanged); } catch (_) {}
//     _tab.dispose();
//     _pageController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isLoggedIn = (context.watch<AuthProviderSignIn>().idToken?.isNotEmpty ?? false);
//     return Scaffold(
//       backgroundColor: AppColors.blackBackground,
//       body: Stack(
//         children: [
//           // Base content (always visible behind the overlay so users can
//           // see what we offer while blurred when logged out)
//           Column(
//             children: [
//           Container(
//             width: double.infinity,
//             color: Colors.amber.withOpacity(0.15),
//             padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
//             child: const Text(
//               'Disclaimer: All signals and information on this page are for academic purpose only. This is not financial advice.',
//               style: TextStyle(
//                 color: Colors.amber,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 15,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ),
//           TabBar(
//             controller: _tab,
//             tabs: const [
//               Tab(text: 'Active'),
//               Tab(text: 'Inactive'),
//             ],
//           ),
//           Expanded(
//             child: TabBarView(
//               controller: _tab,
//               children: [
//                 _buildActive(),
//                 _buildInactive(),
//               ],
//             ),
//           ),
//             ],
//           ),
//
//           if (!isLoggedIn)
//             Positioned.fill(
//               child: ClipRRect(
//                 borderRadius: BorderRadius.zero,
//                 child: BackdropFilter(
//                   filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
//                   child: Container(
//                     color: Colors.black.withOpacity(0.35),
//                     alignment: Alignment.center,
//                     child: Container(
//                       width: 420,
//                       padding: const EdgeInsets.all(24),
//                       decoration: BoxDecoration(
//                         color: Colors.black.withOpacity(0.55),
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(color: Colors.white24, width: 1),
//                         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 20)],
//                       ),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const Icon(Icons.insights_outlined, size: 48, color: Colors.white),
//                           const SizedBox(height: 12),
//                           const Text(
//                             'Want smarter trading signals?',
//                             style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
//                             textAlign: TextAlign.center,
//                           ),
//                           const SizedBox(height: 8),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                             child: Text(
//                               'Login to view the full trade: chart, theory, and live commentary, plus the AI conviction score and a step-by-step rationale.',
//                               style: const TextStyle(color: Colors.white70),
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               ElevatedButton.icon(
//                                 onPressed: () {
//                                   final rd = Router.of(context).routerDelegate;
//                                   if (rd is RootRouterDelegate) {
//                                     rd.goLogin();
//                                   } else {
//                                     Navigator.of(context).pushNamed('/login');
//                                   }
//                                 },
//                                 icon: const Icon(Icons.login),
//                                 label: const Text('Login to Learnings'),
//                                 style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
//                               ),
//                               const SizedBox(width: 12),
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context),
//                                 child: const Text('Maybe later'),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   // Reusable method for loading and error state handling
//   Widget? _buildLoadingOrError(bool isLoading, String? error) {
//     if (isLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }
//     if (error != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Text(
//             'Could not load trades:\n$error',
//             textAlign: TextAlign.center,
//             style: const TextStyle(color: Colors.redAccent),
//           ),
//         ),
//       );
//     }
//     return null; // No loading or error
//   }
//
//   // Reusable method for building trade cards grid
//   Widget _buildTradeCardsGrid(List<Map<String, dynamic>> trades) {
//     final isPremiumExpired = _isPremiumExpired(context);
//
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         // Use 1 column for mobile, 2 for tablet, 3+ for desktop
//         int crossAxisCount = 3;
//         double aspectRatio = 0.8;
//         if (constraints.maxWidth < 600) {
//           crossAxisCount = 1;
//           aspectRatio = 1.2;
//         } else if (constraints.maxWidth < 900) {
//           crossAxisCount = 2;
//           aspectRatio = 1.0;
//         }
//         return GridView.builder(
//           padding: const EdgeInsets.all(12),
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: crossAxisCount,
//             childAspectRatio: aspectRatio,
//             crossAxisSpacing: 12,
//             mainAxisSpacing: 12,
//           ),
//           itemCount: trades.length,
//               itemBuilder: (context, i) {
//             final t = trades[i];
//             return _TradeCard(
//               trade: t,
//               isPremiumExpired: isPremiumExpired,
//               onPremiumRequired: isPremiumExpired ? () => _showRechargeDialog(context) : null,
//               onTap: () {
//                 // Analytics: signal viewed
//                 try {
//                   final id = t["_id"]?.toString() ?? '';
//                   final ticker = t["stock_ticker"]?.toString() ?? '';
//                   final name = t["stock_name"]?.toString() ?? '';
//                   if (id.isNotEmpty) AppAnalytics.logSignalViewed(id, ticker: ticker, name: name);
//                 } catch (_) {}
//                 // Always navigate with Navigator to the details screen (no per-signal route IDs).
//                 Navigator.of(context).push(
//                   MaterialPageRoute(
//                     builder: (_) => SignalsDetailsScreen(trade: t),
//                   ),
//                 );
//               },
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildActive() {
//     // Check for loading or error states
//     final loadingOrError = _buildLoadingOrError(_loading, _error);
//     if (loadingOrError != null) return loadingOrError;
//
//     // Check if premium is expired
//     final isPremiumExpired = _isPremiumExpired(context);
//
//     if (_active.isEmpty) {
//       // If premium is expired, show premium required message instead
//       if (isPremiumExpired) {
//         return _buildPremiumRequiredMessage('active trades');
//       }
//
//       // Otherwise, show normal empty message
//       return const Center(
//         child: Text('No active trades right now.', style: TextStyle(color: Colors.white70)),
//       );
//     }
//
//     return Column(
//       children: [
//         Expanded(
//           child: _buildTradeCardsGrid(_active),
//         ),
//         const SizedBox(height: 8),
//         _buildPaginationControls(
//           totalPages: _totalPages, 
//           currentPage: _page, 
//           isBusy: _loading,
//           totalTrades: _totalTrades,
//           onPrevious: _prevPage,
//           onNext: _nextPage,
//           canGoPrev: _page > 1,
//           canGoNext: _page < _totalPages,
//           onPageSelected: (p) {
//             setState(() => _page = p);
//             _fetchActive();
//           },
//         ),
//         const SizedBox(height: 12),
//       ],
//     );
//   }
//
//   Widget _buildInactive() {
//     // Check for loading or error states
//     final loadingOrError = _buildLoadingOrError(_inactiveLoading, _inactiveError);
//     if (loadingOrError != null) return loadingOrError;
//
//     if (_inactive.isEmpty) {
//       // Always show the normal empty message for inactive trades, regardless of premium status
//       return const Center(
//         child: Text('No inactive trades right now.', style: TextStyle(color: Colors.white70)),
//       );
//     }
//
//     return Column(
//       children: [
//         Expanded(
//           child: _buildTradeCardsGrid(_inactive),
//         ),
//         const SizedBox(height: 8),
//         _buildPaginationControls(
//           totalPages: _inactiveTotalPages, 
//           currentPage: _inactivePage, 
//           isBusy: _inactiveLoading,
//           totalTrades: _inactiveTotalTrades,
//           onPrevious: _inactivePrevPage,
//           onNext: _inactiveNextPage,
//           canGoPrev: _inactivePage > 1,
//           canGoNext: _inactivePage < _inactiveTotalPages,
//           onPageSelected: (p) {
//             setState(() => _inactivePage = p);
//             _fetchInactive();
//           },
//         ),
//         const SizedBox(height: 12),
//       ],
//     );
//   }
//
//   // Reusable method for pagination controls
//   Widget _buildPaginationControls({
//     required int totalPages,
//     required int currentPage,
//     required bool isBusy,
//     required int totalTrades,
//     required VoidCallback onPrevious,
//     required VoidCallback onNext,
//     required bool canGoPrev,
//     required bool canGoNext,
//     required ValueChanged<int> onPageSelected,
//   }) {
//     return Row(
//       children: [
//         Expanded(
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               IconButton(
//                 tooltip: 'Previous list page',
//                 onPressed: canGoPrev && !isBusy ? onPrevious : null,
//                 icon: const Icon(Icons.chevron_left),
//               ),
//               ..._smartPagination(
//                 totalPages: totalPages,
//                 currentPage: currentPage,
//                 isBusy: isBusy,
//                 onTap: onPageSelected,
//               ),
//               IconButton(
//                 tooltip: 'Next list page',
//                 onPressed: canGoNext && !isBusy ? onNext : null,
//                 icon: const Icon(Icons.chevron_right),
//               ),
//             ],
//           ),
//         ),
//         Text('Total trades: $totalTrades', style: const TextStyle(color: Colors.white38, fontSize: 14)),
//         const SizedBox(width: 16),
//       ],
//     );
//   }
//
//   List<Widget> _smartPagination({
//     required int totalPages,
//     required int currentPage,
//     required bool isBusy,
//     required ValueChanged<int> onTap,
//   }) {
//     final widgets = <Widget>[];
//     void add(int p) {
//       final isCur = p == currentPage;
//       widgets.add(
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 2),
//           child: ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: isCur ? AppColors.accent : AppColors.cardBackground,
//               foregroundColor: isCur ? Colors.white : AppColors.textPrimary,
//               minimumSize: const Size(36, 36),
//               padding: EdgeInsets.zero,
//             ),
//             onPressed: (!isBusy && p != currentPage) ? () => onTap(p) : null,
//             child: Text('$p'),
//           ),
//         ),
//       );
//     }
//     if (totalPages <= 7) {
//       for (var i = 1; i <= totalPages; i++) add(i);
//     } else {
//       add(1);
//       if (currentPage > 4) widgets.add(const _Ellipsis());
//       final start = (currentPage - 2).clamp(2, totalPages - 1);
//       final end = (currentPage + 2).clamp(2, totalPages - 1);
//       for (var i = start; i <= end; i++) add(i);
//       if (currentPage < totalPages - 3) widgets.add(const _Ellipsis());
//       add(totalPages);
//     }
//     return widgets;
//   }
// }
//
// class _Ellipsis extends StatelessWidget {
//   const _Ellipsis();
//   @override
//   Widget build(BuildContext context) {
//     return const Padding(
//       padding: EdgeInsets.symmetric(horizontal: 4),
//       child: Text('...', style: TextStyle(color: Colors.white70)),
//     );
//   }
// }
//
// // Trade Card Component
// class _TradeCard extends StatelessWidget {
//   final Map<String, dynamic> trade;
//   final VoidCallback onTap;
//   final bool isPremiumExpired;
//   final VoidCallback? onPremiumRequired;
//
//   const _TradeCard({
//     required this.trade,
//     required this.onTap,
//     this.isPremiumExpired = false,
//     this.onPremiumRequired,
//   });
//
//   Widget _imagePlaceholder() {
//     return Container(
//       color: const Color(0xFF2A2A2A),
//       child: const Center(
//         child: Icon(Icons.image_not_supported, color: Colors.white54, size: 48),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final name = '${trade["stock_name"] ?? ""}';
//     final ticker = '${trade["stock_ticker"] ?? ""}';
//     final entry = '${trade["entry_range"] ?? "-"}';
//     final exit = '${trade["exit_range"] ?? "-"}';
//     final id = trade["_id"]?.toString() ?? "";
//     final svc = TradeService();
//
//     final isMobile = MediaQuery.of(context).size.width < 600;
//     return Padding(
//       padding: const EdgeInsets.all(8),
//       child: InkWell(
//         onTap: isPremiumExpired && onPremiumRequired != null
//             ? onPremiumRequired! // Show recharge dialog when premium is expired
//             : onTap,
//         child: Stack(
//           children: [
//             Card(
//           color: const Color(0xFF1E1E1E),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//           child: isMobile
//               ? Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     ClipRRect(
//                       borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
//                       child: SizedBox(
//                         height: 180,
//                         child: id.isEmpty
//                             ? _imagePlaceholder()
//                             : FutureBuilder<Uint8List?>(
//                                 future: svc.fetchTradeImage(context: context, id: id),
//                                 builder: (context, snapshot) {
//                                   if (snapshot.connectionState == ConnectionState.waiting) {
//                                     return const Center(child: CircularProgressIndicator());
//                                   }
//                                   if (snapshot.hasError || snapshot.data == null) {
//                                     return _imagePlaceholder();
//                                   }
//                                   return Image.memory(
//                                     snapshot.data!,
//                                     fit: BoxFit.cover,
//                                     errorBuilder: (_, __, ___) => _imagePlaceholder(),
//                                   );
//                                 },
//                               ),
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Center(
//                             child: Text('$name ($ticker)',
//                                 style: const TextStyle(
//                                     color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
//                           ),
//                           const SizedBox(height: 8),
//                           Row(
//                             children: [
//                               Expanded(child: _pill('Entry', entry)),
//                               const SizedBox(width: 4),
//                               Expanded(child: _pill('Exit', exit)),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 )
//               : Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     Expanded(
//                       flex: 3,
//                       child: ClipRRect(
//                         borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
//                         child: id.isEmpty
//                             ? _imagePlaceholder()
//                             : FutureBuilder<Uint8List?>(
//                                 future: svc.fetchTradeImage(context: context, id: id),
//                                 builder: (context, snapshot) {
//                                   if (snapshot.connectionState == ConnectionState.waiting) {
//                                     return const Center(child: CircularProgressIndicator());
//                                   }
//                                   if (snapshot.hasError || snapshot.data == null) {
//                                     return _imagePlaceholder();
//                                   }
//                                   return Image.memory(
//                                     snapshot.data!,
//                                     fit: BoxFit.cover,
//                                     errorBuilder: (_, __, ___) => _imagePlaceholder(),
//                                   );
//                                 },
//                               ),
//                       ),
//                     ),
//                     Expanded(
//                       flex: 1,
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             Center(
//                               child: Text('$name ($ticker)',
//                                   style: const TextStyle(
//                                       color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
//                             ),
//                             const SizedBox(height: 8),
//                             Row(
//                               children: [
//                                 Expanded(child: _pill('Entry', entry)),
//                                 const SizedBox(width: 4),
//                                 Expanded(child: _pill('Exit', exit)),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//         ),
//             // Enhanced frosted glass overlay for premium-expired users
//             if (isPremiumExpired)
//               Positioned.fill(
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(14),
//                   child: BackdropFilter(
//                     filter: ui.ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
//                     child: Container(
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                           colors: [
//                             Colors.black.withOpacity(0.6),
//                             Colors.black.withOpacity(0.8),
//                           ],
//                         ),
//                         borderRadius: BorderRadius.circular(14),
//                         border: Border.all(
//                           color: Colors.white.withOpacity(0.2),
//                           width: 0.5,
//                         ),
//                       ),
//                       child: Center(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
//                                 shape: BoxShape.circle,
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.black.withOpacity(0.3),
//                                     spreadRadius: 1,
//                                     blurRadius: 8,
//                                     offset: const Offset(0, 2),
//                                   ),
//                                 ],
//                               ),
//                               child: const Icon(
//                                 Icons.lock_outline,
//                                 color: Colors.white,
//                                 size: 32,
//                               ),
//                             ),
//                             const SizedBox(height: 16),
//                             Container(
//                               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                               decoration: BoxDecoration(
//                                 color: Colors.black.withOpacity(0.6),
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: const Text(
//                                 'Premium Required',
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 16,
//                                   letterSpacing: 0.5,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(height: 8),
//                             const Text(
//                               // 'Tap to unlock',
//                               'Access expired',
//                               style: TextStyle(
//                                 color: Colors.white70,
//                                 fontSize: 14,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _pill(String label, String value) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//       decoration: BoxDecoration(
//         color: const Color(0xFF2A2A2A),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         children: [
//           Text('$label: ',
//               style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
//           Expanded(
//             child: Text(value, style: const TextStyle(color: Colors.white), overflow: TextOverflow.ellipsis),
//           ),
//         ],
//       ),
//     );
//   }
// }
