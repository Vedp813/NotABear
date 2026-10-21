// Removed: Signals discontinued (trade-idea service storage gone). Kept commented for reference.
// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:http/http.dart' as http;
// import '../provider/auth_provider.dart';
//
// class TradeService {
//   // Simple in-memory cache for trade images
//   static final Map<String, Uint8List> _imageCache = {};
//   /// Fetches image bytes for a trade, using Bearer token for authentication
//   Future<Uint8List?> fetchTradeImage({
//     required BuildContext context,
//     required String id,
//   }) async {
//     try {
//       if (_imageCache.containsKey(id)) {
//         return _imageCache[id]!;
//       }
//       final authProvider = Provider.of<AuthProviderSignIn>(context, listen: false);
//       // Ensure we always use a valid token (web tabs can pause auto-refresh)
//       final token = await authProvider.getFreshIdToken() ?? authProvider.idToken;
//       if (token == null || token.isEmpty) {
//         throw Exception('Authentication token not found');
//       }
//       final uri = Uri.https(_host, '$_base/get-trade-image/$id');
//       var res = await http.get(uri, headers: {'Authorization': 'Bearer $token'});
//       // If the token expired while the tab was sleeping, refresh and retry once
//       if (res.statusCode == 401) {
//         final refreshed = await authProvider.getFreshIdToken();
//         if ((refreshed ?? '').isNotEmpty) {
//           res = await http.get(uri, headers: {'Authorization': 'Bearer $refreshed'});
//         }
//       }
//       if (res.statusCode == 200) {
//         _imageCache[id] = res.bodyBytes;
//         return res.bodyBytes;
//       } else {
//         throw Exception('Image fetch failed (${res.statusCode}): ${res.body}');
//       }
//     } catch (e) {
//       // Optionally log error or show snackbar
//       return null;
//     }
//   }
//   static const _host = 'tradeideaservice-production.up.railway.app';
//   static const _base = '/api/v1/trade';
//
//   /// GET /get-trades?active=...&page=...&limit=...
//   Future<List<Map<String, dynamic>>> fetchTrades({
//     required BuildContext context,
//     required bool active,
//     required int page,
//     required int limit,
//   }) async {
//     try {
//       final authProvider = Provider.of<AuthProviderSignIn>(
//         context,
//         listen: false,
//       );
//       // Ensure we always use a valid token (background tabs may miss refresh)
//       final token = await authProvider.getFreshIdToken() ?? authProvider.idToken;
//       if (token == null || token.isEmpty) {
//         throw Exception('Authentication token not found');
//       }
//
//       final uri = Uri.https(
//         _host,
//         '$_base/get-trades',
//         {
//           'active': active.toString(),
//           'page': '$page',
//           'limit': '$limit',
//         },
//       );
//
//       var res = await http.get(
//         uri,
//         headers: {
//           'Accept': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );
//
//       // Token may have expired during a long idle period; refresh and retry once
//       if (res.statusCode == 401) {
//         final refreshed = await authProvider.getFreshIdToken();
//         if ((refreshed ?? '').isNotEmpty) {
//           res = await http.get(
//             uri,
//             headers: {
//               'Accept': 'application/json',
//               'Authorization': 'Bearer $refreshed',
//             },
//           );
//         }
//       }
//
//       if (res.statusCode == 200) {
//         final body = jsonDecode(res.body) as Map<String, dynamic>;
//         final list = (body['data'] as List? ?? <dynamic>[]);
//         return List<Map<String, dynamic>>.from(list);
//       } else {
//         throw Exception('GET $uri failed (${res.statusCode}): ${res.body}');
//       }
//     } catch (e) {
//       // Optionally, you can show a snackbar or log error here
//       throw Exception('Error fetching trades: $e');
//     }
//   }
// }
