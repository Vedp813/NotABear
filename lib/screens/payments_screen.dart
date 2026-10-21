// Removed: payments discontinued (Razorpay gone). Kept commented for reference.
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:screener/config.dart';
// import '../constants/app_theme.dart';
// import '../provider/auth_provider.dart';
// import 'dart:html';
// import 'dart:js' as js;
// import 'package:js/js.dart';
// import '../services/payments_service.dart';
// import '../main.dart';
//
// class PaymentsScreen extends StatefulWidget {
//   const PaymentsScreen({super.key});
//
//   @override
//   State<PaymentsScreen> createState() => _PaymentsScreenState();
// }
//
// class _PaymentsScreenState extends State<PaymentsScreen> {
//   // Helper widget for plan features with tick
//   Widget _planFeature(String text) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.max,
//         children: [
//           Icon(Icons.check_circle, color: AppColors.accent, size: 20),
//           const SizedBox(width: 8),
//           Flexible(
//             child: Text(
//               text,
//               style: AppTextStyles.bodyLarge,
//               textAlign: TextAlign.center,
//               maxLines: null,
//               softWrap: true,
//               overflow: TextOverflow.visible,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   bool _isLoading = false;
//   Future<void> _openCheckoutWeb(int amount, String planName) async {
//     final authProvider = Provider.of<AuthProviderSignIn>(
//       context,
//       listen: false,
//     );
//
//     final svc = const PaymentsService();
//     final data = await svc.createOrder(
//       context: context,
//       amount: amount,
//       receipt: 'receipt_${DateTime.now().millisecondsSinceEpoch}',
//     );
//
//     // Use the key from backend or fallback to your test key
//     final keyToUse = data['key'] ?? razorpayKey;
//
//     final options = {
//       'key': keyToUse,
//       'amount': data['amount'],
//       'currency': data['currency'] ?? 'INR',
//       'name': 'Notabear',
//       'description': planName,
//       'order_id': data['order_id'],
//       // 'image' removed as per user request
//       'handler': allowInterop((rawResp) async {
//         try {
//           if (mounted) setState(() => _isLoading = true);
//           // Wait for the backend to update and fetch the new expiry date
//           await authProvider.fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);
//           if (mounted) setState(() => _isLoading = false);
//
//           // Safely extract only the fields we need to avoid dumping opaque JS objects
//           String paymentId = 'unknown';
//           try {
//             final jsObj = js.JsObject.fromBrowserObject(rawResp);
//             final v = jsObj['razorpay_payment_id'];
//             if (v != null) paymentId = v.toString();
//           } catch (_) {}
//
//           window.alert('Payment successful! Payment ID: ' + paymentId);
//           // Keep console clean: log only minimal info
//           // ignore: avoid_print
//           print('Payment success id=' + paymentId);
//         } catch (e, st) {
//           // ignore: avoid_print
//           print('Razorpay handler error: ' + e.toString() + '\n' + st.toString());
//         }
//       }),
//       'prefill': {
//         'name': authProvider.displayName ?? 'User',
//         'email': authProvider.email ?? 'user@example.com',
//         // contact field fully removed to hide phone field
//       },
//       'theme': {'color': '#3399cc'},
//     };
//
//     // Create Razorpay instance and open popup
//     final razorpay = js.context.callMethod('Razorpay', [
//       js.JsObject.jsify(options),
//     ]);
//     razorpay.callMethod('open');
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.blackBackground,
//       body: Stack(
//         children: [
//           SafeArea(
//             child: _isLoading
//                 ? const Center(
//                     child: CircularProgressIndicator(color: AppColors.accent),
//                   )
//                 : SingleChildScrollView(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Column(
//                       children: [
//                         const SizedBox(height: 16),
//                         Text(
//                           'Choose Your Plan',
//                           style: Theme.of(context).textTheme.headlineMedium
//                               ?.copyWith(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                           textAlign: TextAlign.center,
//                         ),
//                         const SizedBox(height: 32),
//                         LayoutBuilder(
//                           builder: (context, constraints) {
//                             final isMobile = constraints.maxWidth < 800;
//
//                             if (isMobile) {
//                               // Mobile layout: Stack cards vertically
//                               final planFeatures = [
//                                 'Unlimited queries',
//                                 'Analyse stocks',
//                                 'Screen stocks',
//                                 'Lock in today — new amazing features could raise the price soon ;)',
//                               ];
//                               return Column(
//                                 children: [
//                                   _buildPlanCard(
//                                     context,
//                                     title: 'Monthly Unlimited',
//                                     price: '₹ 99',
//                                     period: '/mo',
//                                     features: planFeatures,
//                                     amount: 99,
//                                   ),
//                                   const SizedBox(height: 16),
//                                   _buildPlanCard(
//                                     context,
//                                     title: 'Yearly Unlimited',
//                                     price: '₹ 999',
//                                     period: '/yr',
//                                     features: planFeatures,
//                                     amount: 999,
//                                   ),
//                                 ],
//                               );
//                             } else {
//                               // Desktop layout: Horizontal row
//                               final planFeatures = [
//                                 'Unlimited queries',
//                                 'Analyse stocks',
//                                 'Screen stocks',
//                                 'Lock in today — new amazing features could raise the price soon ;)',
//                               ];
//                               return Padding(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 48.0,
//                                 ),
//                                 child: Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Expanded(
//                                       child: _buildPlanCard(
//                                         context,
//                                         title: 'Monthly Unlimited',
//                                         price: '₹ 99',
//                                         period: '/mo',
//                                         features: planFeatures,
//                                         amount: 99,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 32),
//                                     Expanded(
//                                       child: _buildPlanCard(
//                                         context,
//                                         title: 'Yearly Unlimited',
//                                         price: '₹ 999',
//                                         period: '/yr',
//                                         features: planFeatures,
//                                         amount: 999,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               );
//                             }
//                           },
//                         ),
//                         const SizedBox(height: 32),
//                       ],
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showLoginPopup() {
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (ctx) {
//         return Dialog(
//           backgroundColor: Colors.black.withOpacity(0.55),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//           child: Container(
//             padding: const EdgeInsets.all(24),
//             width: 420,
//             decoration: BoxDecoration(
//               color: Colors.black.withOpacity(0.55),
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(color: Colors.white24, width: 1),
//               boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 20)],
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Icon(Icons.lock_outline, size: 44, color: Colors.white),
//                 const SizedBox(height: 12),
//                 const Text('Login required', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 8),
//                 const Text('Please login to purchase a plan', style: TextStyle(color: Colors.white70)),
//                 const SizedBox(height: 16),
//                 ElevatedButton.icon(
//                   onPressed: () {
//                     final rd = Router.of(context).routerDelegate;
//                     if (rd is RootRouterDelegate) {
//                       rd.goLogin();
//                     } else {
//                       Navigator.of(context).pushNamed('/login');
//                     }
//                   },
//                   icon: const Icon(Icons.login),
//                   label: const Text('Login to Continue'),
//                 )
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildPlanCard(
//     BuildContext context, {
//     required String title,
//     required String price,
//     required String period,
//     required List<String> features,
//     required int amount,
//   }) {
//     // Unified plan card for both monthly and yearly, with identical structure for consistent sizing
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
//       constraints: const BoxConstraints(minHeight: 370, maxWidth: 420),
//       padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
//       decoration: BoxDecoration(
//         color: AppColors.cardBackground,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: AppColors.accent.withOpacity(0.18), width: 2),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.16),
//             blurRadius: 16,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.max,
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           const SizedBox(height: 8),
//           // Price row: show discount and original price only for yearly plan
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Text(
//                 price,
//                 style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                   color: AppColors.accent,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 28,
//                 ),
//               ),
//               if (title.toLowerCase().contains('year')) ...[
//                 const SizedBox(width: 8),
//                 // Original price (strikethrough, grey)
//                 Text(
//                   '₹ 1188',
//                   style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                     color: Colors.grey,
//                     fontWeight: FontWeight.w500,
//                     decoration: TextDecoration.lineThrough,
//                     fontSize: 18,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 // Discount percent pill
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 2,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.accent,
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: const Text(
//                     '-19%',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ),
//               ],
//               const SizedBox(width: 8),
//               Text(
//                 period,
//                 style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           // Plan title
//           Text(
//             title,
//             style: AppTextStyles.heading2.copyWith(
//               fontSize: 22,
//               fontWeight: FontWeight.w700,
//             ),
//             textAlign: TextAlign.center,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//           ),
//           const SizedBox(height: 16),
//           // List of features, each with a tick, one per line
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: features.map((feature) => _planFeature(feature)).toList(),
//           ),
//           const SizedBox(height: 28),
//           // Get Plan button wraps content
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.accent,
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               elevation: 0,
//               padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
//               textStyle: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 17,
//               ),
//             ),
//             onPressed: () {
//               final isLoggedIn = (context.read<AuthProviderSignIn>().idToken?.isNotEmpty ?? false);
//               if (!isLoggedIn) {
//                 _showLoginPopup();
//               } else {
//                 _openCheckoutWeb(amount, title);
//               }
//             },
//             child: const Text('Get This Plan'),
//           ),
//         ],
//       ),
//     );
//   }
// }
