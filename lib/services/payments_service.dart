// Removed: payments discontinued (Razorpay gone). Kept commented for reference.
// import 'dart:convert';
// import 'package:flutter/widgets.dart';
// import 'package:http/http.dart' as http;
// import '../config.dart';
// import 'package:provider/provider.dart';
// import '../provider/auth_provider.dart';
//
// class PaymentsService {
//   const PaymentsService();
//
//   Future<Map<String, dynamic>> createOrder({
//     required BuildContext context,
//     required int amount,
//     required String receipt,
//   }) async {
//     final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
//     final token = auth.idToken;
//
//     final uri = Uri.parse('$baseUrl/api/v1/payments/create-order');
//     final res = await http.post(
//       uri,
//       headers: {
//         'Content-Type': 'application/json',
//         if (token != null && token.isNotEmpty)
//           'Authorization': 'Bearer $token',
//       },
//       body: jsonEncode({
//         'amount': amount,
//         'receipt': receipt,
//       }),
//     );
//
//     if (res.statusCode == 200) {
//       final decoded = jsonDecode(res.body);
//       return Map<String, dynamic>.from(decoded);
//     }
//
//     throw Exception(
//       'Failed to create order (${res.statusCode}): ${res.body}',
//     );
//   }
//
//   Future<Map<String, dynamic>> fetchPaymentHistory({
//     required BuildContext context,
//     required int page,
//     required int limit,
//   }) async {
//     final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
//     final token = auth.idToken;
//
//     if (token == null || token.isEmpty) {
//       throw Exception('Authentication token not found');
//     }
//
//     final uri = Uri.parse('$baseUrl/api/v1/payments/payment-history');
//     final res = await http.post(
//       uri,
//       headers: {
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer $token',
//       },
//       body: jsonEncode({'page': page, 'limit': limit}),
//     );
//
//     if (res.statusCode == 200) {
//       final decoded = jsonDecode(res.body);
//       return Map<String, dynamic>.from(decoded);
//     }
//
//     throw Exception(
//       'Failed to fetch payment history (${res.statusCode}): ${res.body}',
//     );
//   }
// }
