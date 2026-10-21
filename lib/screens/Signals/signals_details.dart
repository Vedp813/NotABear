// Removed: Signals discontinued (trade-idea service storage gone). Kept commented for reference.
// import 'package:flutter/material.dart';
// import 'dart:typed_data';
// import '../../services/trade_service.dart';
//
// class SignalsDetailsScreen extends StatefulWidget {
//   final Map<String, dynamic> trade;
//   const SignalsDetailsScreen({Key? key, required this.trade}) : super(key: key);
//
//   @override
//   State<SignalsDetailsScreen> createState() => _SignalsDetailsScreenState();
// }
//
// class _SignalsDetailsScreenState extends State<SignalsDetailsScreen> {
//   bool _isFullScreenImage = false;
//   late TransformationController _transformController;
//
//   @override
//   void initState() {
//     super.initState();
//     _transformController = TransformationController();
//   }
//
//   @override
//   void dispose() {
//     _transformController.dispose();
//     super.dispose();
//   }
//
//   Color _getRiskColor(String risk) {
//     switch (risk.toLowerCase()) {
//       case 'low':
//         return Colors.green;
//       case 'medium':
//         return Colors.orange;
//       case 'high':
//         return Colors.red;
//       default:
//         return Colors.grey;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final id = widget.trade["_id"]?.toString() ?? "";
//     final svc = TradeService();
//     final isWide = MediaQuery.of(context).size.width > 700;
//
//     Widget imageWidget = id.isEmpty
//         ? _imagePlaceholder()
//         : FutureBuilder(
//             future: svc.fetchTradeImage(context: context, id: id),
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//               if (snapshot.hasError || snapshot.data == null) {
//                 return _imagePlaceholder();
//               }
//
//               return _isFullScreenImage 
//                 ? _buildFullScreenImage(snapshot.data as Uint8List)
//                 : GestureDetector(
//                     onTap: () {
//                       setState(() => _isFullScreenImage = true);
//                     },
//                     child: Stack(
//                       alignment: Alignment.bottomRight,
//                       children: [
//                         Image.memory(
//                           snapshot.data as Uint8List,
//                           fit: BoxFit.contain,
//                           width: double.infinity,
//                           height: double.infinity,
//                           errorBuilder: (_, __, ___) => _imagePlaceholder(),
//                         ),
//                         Positioned(
//                           bottom: 12,
//                           right: 12,
//                           child: Container(
//                             decoration: BoxDecoration(
//                               gradient: LinearGradient(
//                                 colors: [
//                                   Colors.black.withOpacity(0.7),
//                                   Colors.black.withOpacity(0.5),
//                                 ],
//                               ),
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(
//                                 color: Colors.white.withOpacity(0.2),
//                                 width: 1,
//                               ),
//                             ),
//                             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                             child: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: const [
//                                 Icon(
//                                   Icons.zoom_in,
//                                   color: Colors.white,
//                                   size: 18,
//                                 ),
//                                 SizedBox(width: 6),
//                                 Text(
//                                   'View Full',
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//             },
//           );
//
//     Widget detailsColumn = Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             const Color(0xFF1E1E1E),
//             const Color(0xFF2A2A2A),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: Colors.white.withOpacity(0.1),
//           width: 1,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.3),
//             blurRadius: 20,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Card header with gradient
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   Colors.blue.shade600.withOpacity(0.3),
//                   Colors.purple.shade600.withOpacity(0.2),
//                 ],
//               ),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//                 topRight: Radius.circular(20),
//               ),
//               border: Border(
//                 bottom: BorderSide(
//                   color: Colors.white.withOpacity(0.1),
//                   width: 1,
//                 ),
//               ),
//             ),
//             child: Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.blue.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: const Icon(
//                     Icons.show_chart,
//                     color: Colors.blue,
//                     size: 24,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 const Text(
//                   'Trade Details',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 20,
//                     color: Colors.white,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Card body with enhanced styling
//           Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _kvEnhanced('Stock Name', '${widget.trade["stock_name"] ?? "-"}', Icons.business),
//                 _kvEnhanced('Ticker', '${widget.trade["stock_ticker"] ?? "-"}', Icons.label),
//                 const Divider(color: Color(0xFF3A3A3A), height: 32),
//                 _kvEnhanced('Entry Range', '${widget.trade["entry_range"] ?? "-"}', Icons.login, valueColor: Colors.greenAccent),
//                 _kvEnhanced('Exit Range', '${widget.trade["exit_range"] ?? "-"}', Icons.logout, valueColor: Colors.orangeAccent),
//                 _kvEnhanced('Stop loss', '${widget.trade["stop_loss"] ?? "-"}', Icons.warning_amber_rounded, valueColor: Colors.redAccent),
//                 const Divider(color: Color(0xFF3A3A3A), height: 32),
//                 _kvWithBadge('Risk', '${widget.trade["risk"] ?? "-"}', Icons.shield, _getRiskColor(widget.trade["risk"] ?? "")),
//                 _kvEnhanced('Conviction (AI backed)', '${widget.trade["conviction_level"] ?? "-"}', Icons.star, valueColor: Colors.amberAccent),
//                 _kvEnhanced('Timeframe', '${widget.trade["timeframe"] ?? "-"}', Icons.access_time),
//                 _kvEnhanced('Date', '${widget.trade["date"] ?? "-"}', Icons.calendar_today),
//                 if (widget.trade['profit_made'] != null) ...[
//                   const Divider(color: Color(0xFF3A3A3A), height: 32),
//                   _kvProfit('Profit made', '${widget.trade["profit_made"]}'),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//
//     Widget theoryCard = Container(
//       margin: const EdgeInsets.only(bottom: 20, top: 20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             const Color(0xFF2A2A2A),
//             const Color(0xFF1E1E1E),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: Colors.amber.withOpacity(0.3),
//           width: 1,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.amber.withOpacity(0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [Colors.amber.shade600, Colors.orange.shade600],
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.amber.withOpacity(0.3),
//                         blurRadius: 8,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: const Icon(
//                     Icons.psychology,
//                     color: Colors.white,
//                     size: 22,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 const Text(
//                   'Theory',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 20,
//                     color: Colors.white,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.3),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: Colors.white.withOpacity(0.05),
//                   width: 1,
//                 ),
//               ),
//               child: Text(
//                 '${widget.trade["theory"] ?? "-"}',
//                 style: const TextStyle(
//                   color: Color(0xFFE0E0E0),
//                   fontSize: 15,
//                   height: 1.6,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//
//     Widget commentaryCard = Container(
//       margin: const EdgeInsets.only(bottom: 20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             const Color(0xFF2A2A2A),
//             const Color(0xFF1E1E1E),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: Colors.lightBlue.withOpacity(0.3),
//           width: 1,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.lightBlue.withOpacity(0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [Colors.blue.shade600, Colors.cyan.shade600],
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.blue.withOpacity(0.3),
//                         blurRadius: 8,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: const Icon(
//                     Icons.forum,
//                     color: Colors.white,
//                     size: 22,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 const Text(
//                   'Live Commentary',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 20,
//                     color: Colors.white,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.3),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: Colors.white.withOpacity(0.05),
//                   width: 1,
//                 ),
//               ),
//               child: Text(
//                 '${widget.trade["live_commentary"] ?? "-"}',
//                 style: const TextStyle(
//                   color: Color(0xFFE0E0E0),
//                   fontSize: 15,
//                   height: 1.6,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//
//     return Scaffold(
//       backgroundColor: const Color(0xFF121212),
//       appBar: AppBar(
//         title: Text(
//           '${widget.trade["stock_name"] ?? "Trade Details"}',
//           style: const TextStyle(
//             fontWeight: FontWeight.bold,
//           ),
//           overflow: TextOverflow.ellipsis,
//         ),
//         actions: [
//           if (_isFullScreenImage) 
//             IconButton(
//               icon: const Icon(Icons.close),
//               tooltip: 'Exit full screen',
//               onPressed: () => setState(() => _isFullScreenImage = false),
//             ),
//         ],
//         automaticallyImplyLeading: !_isFullScreenImage,
//         elevation: _isFullScreenImage ? 0 : 2,
//         backgroundColor: _isFullScreenImage ? Colors.black : const Color(0xFF1E1E1E),
//       ),
//       body: _isFullScreenImage 
//           ? imageWidget
//           : SingleChildScrollView(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: isWide
//                     ? Row(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Expanded(
//                             flex: 3,
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Container(
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(20),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: Colors.black.withOpacity(0.4),
//                                         blurRadius: 20,
//                                         offset: const Offset(0, 10),
//                                       ),
//                                     ],
//                                   ),
//                                   child: AspectRatio(
//                                     aspectRatio: 16/9,
//                                     child: ClipRRect(
//                                       borderRadius: BorderRadius.circular(20),
//                                       child: imageWidget,
//                                     ),
//                                   ),
//                                 ),
//                                 theoryCard,
//                                 commentaryCard,
//                               ],
//                             ),
//                           ),
//                           const SizedBox(width: 24),
//                           Expanded(
//                             flex: 2,
//                             child: detailsColumn,
//                           ),
//                         ],
//                       )
//                     : Column(
//                         children: [
//                           Container(
//                             margin: const EdgeInsets.only(bottom: 20),
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.4),
//                                   blurRadius: 20,
//                                   offset: const Offset(0, 10),
//                                 ),
//                               ],
//                             ),
//                             child: AspectRatio(
//                               aspectRatio: 16/9,
//                               child: ClipRRect(
//                                 borderRadius: BorderRadius.circular(20),
//                                 child: imageWidget,
//                               ),
//                             ),
//                           ),
//                           Container(
//                             margin: const EdgeInsets.only(bottom: 20),
//                             child: detailsColumn,
//                           ),
//                           theoryCard,
//                           commentaryCard,
//                         ],
//                       ),
//               ),
//             ),
//     );
//   }
//
//   Widget _buildFullScreenImage(Uint8List imageData) {
//     return Stack(
//       children: [
//         GestureDetector(
//           onDoubleTap: () {
//             _transformController.value = Matrix4.identity();
//           },
//           child: InteractiveViewer(
//             transformationController: _transformController,
//             minScale: 0.5,
//             maxScale: 4.0,
//             child: Container(
//               color: Colors.black,
//               child: Center(
//                 child: Image.memory(
//                   imageData,
//                   fit: BoxFit.contain,
//                   errorBuilder: (_, __, ___) => _imagePlaceholder(),
//                 ),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           bottom: 24,
//           left: 0,
//           right: 0,
//           child: Center(
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     Colors.black.withOpacity(0.8),
//                     Colors.black.withOpacity(0.6),
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(24),
//                 border: Border.all(
//                   color: Colors.white.withOpacity(0.2),
//                   width: 1,
//                 ),
//               ),
//               child: const Text(
//                 'Pinch to zoom • Double-tap to reset',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _imagePlaceholder() {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             const Color(0xFF2A2A2A),
//             const Color(0xFF1E1E1E),
//           ],
//         ),
//       ),
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.insert_chart_outlined,
//               color: Colors.white.withOpacity(0.3),
//               size: 80,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'No chart available',
//               style: TextStyle(
//                 color: Colors.white.withOpacity(0.5),
//                 fontSize: 16,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _kvEnhanced(String k, String v, IconData icon, {Color? valueColor}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(
//             icon,
//             color: Colors.white.withOpacity(0.6),
//             size: 20,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   k,
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.6),
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   v,
//                   style: TextStyle(
//                     color: valueColor ?? Colors.white,
//                     fontWeight: FontWeight.w600,
//                     fontSize: 16,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _kvWithBadge(String k, String v, IconData icon, Color badgeColor) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(
//             icon,
//             color: Colors.white.withOpacity(0.6),
//             size: 20,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   k,
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.6),
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: badgeColor.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(
//                       color: badgeColor.withOpacity(0.5),
//                       width: 1,
//                     ),
//                   ),
//                   child: Text(
//                     v,
//                     style: TextStyle(
//                       color: badgeColor,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _kvProfit(String k, String v) {
//     final double? profit = double.tryParse(v);
//     final bool isPositive = profit != null && profit > 0;
//
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: isPositive 
//             ? [Colors.green.withOpacity(0.2), Colors.green.withOpacity(0.1)]
//             : [Colors.red.withOpacity(0.2), Colors.red.withOpacity(0.1)],
//         ),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: isPositive 
//             ? Colors.green.withOpacity(0.3)
//             : Colors.red.withOpacity(0.3),
//           width: 1,
//         ),
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isPositive ? Icons.trending_up : Icons.trending_down,
//             color: isPositive ? Colors.green : Colors.red,
//             size: 28,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   k,
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.7),
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   '${isPositive ? '+' : ''}$v%',
//                   style: TextStyle(
//                     color: isPositive ? Colors.green : Colors.red,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 24,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
