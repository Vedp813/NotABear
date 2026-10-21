import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../constants/header_meta.dart';

/// Fetch company details from backend and return the `data` map.
/// Throws an exception on network or server errors.
Future<Map<String, dynamic>> fetchCompanyDetails(String ticker) async {
  final uri = Uri.parse('$baseUrl/api/v1/stock-details/get?ticker=${Uri.encodeComponent(ticker)}');
  final resp = await http.get(uri, headers: {'Accept': 'application/json'});
  if (resp.statusCode != 200) {
    throw Exception('Server returned ${resp.statusCode}');
  }
  final m = jsonDecode(resp.body) as Map<String, dynamic>;
  if (m['status'] != 'ok' || m['data'] == null) {
    throw Exception('Invalid response');
  }
  return Map<String, dynamic>.from(m['data']);
}

/// Fetch user preferred ratios list from backend.
/// Requires an auth token (e.g., Firebase ID token) passed as [token].
/// Returns a list of keys, e.g. ['current_price', 'market_capitalization', ...]
Future<List<String>> fetchUserPreferredRatios({required String token}) async {
  final uri = Uri.parse('$baseUrl/api/v1/stock-details/user-preferred-ratios');
  final headers = {
    'Accept': 'application/json',
    if (token.isNotEmpty) 'Authorization': 'Bearer $token',
  };
  final resp = await http.get(uri, headers: headers);
  if (resp.statusCode != 200) {
    throw Exception('Preferred ratios: ${resp.statusCode}');
  }
  final m = jsonDecode(resp.body) as Map<String, dynamic>;
  if (m['status'] != 'ok' || m['data'] == null) {
    throw Exception('Preferred ratios: invalid response');
  }
  final data = Map<String, dynamic>.from(m['data']);
  final list = (data['preferred_ratios'] as List<dynamic>? ?? []).map((e) => e.toString());
  return withoutRemovedColumns(list);
}

/// Save user preferred ratios list to backend using PUT.
/// Body: { "preferred_ratios": ["current_price", "return_on_equity", ...] }
Future<void> saveUserPreferredRatios({required String token, required List<String> ratios}) async {
  final uri = Uri.parse('$baseUrl/api/v1/stock-details/user-preferred-ratios');
  final resp = await http.put(
    uri,
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    },
    body: jsonEncode({
      'preferred_ratios': withoutRemovedColumns(ratios),
    }),
  );
  if (resp.statusCode != 200) {
    throw Exception('Save preferred ratios failed: ${resp.statusCode}');
  }
  final m = jsonDecode(resp.body) as Map<String, dynamic>;
  if (m['status'] != 'ok') {
    throw Exception('Save preferred ratios: invalid response');
  }
}
