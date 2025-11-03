import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../config.dart';
import '../provider/auth_provider.dart';

class ScreenService {
  const ScreenService();

  // Public search (no auth required)
  Future<List<Map<String, dynamic>>> searchScreens(String title) async {
    final uri = Uri.parse(
      '$baseUrl/api/v1/screen/search?title=${Uri.encodeQueryComponent(title)}',
    );
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final list = (decoded['data'] as List?) ?? <dynamic>[];
      return List<Map<String, dynamic>>.from(list);
    }
    throw Exception('Search failed (${res.statusCode}): ${res.body}');
  }

  // Public theme-based screens (no auth required)
  Future<List<Map<String, dynamic>>> getThemeBasedScreens({
    int page = 1,
    int limit = 20,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/screen/get-all-theme-based-screens');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'page': page, 'limit': limit}),
    );
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final list = (decoded['data'] as List?) ?? <dynamic>[];
      return List<Map<String, dynamic>>.from(list);
    }
    throw Exception('Theme-based screens failed (${res.statusCode}): ${res.body}');
  }

  // Authenticated: saved screens list
  Future<List<Map<String, dynamic>>> getSavedScreens(BuildContext context) async {
    final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
    final token = auth.idToken ?? '';
    final uri = Uri.parse('$baseUrl/api/v1/screen/get-all');
    final res = await http.post(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final list = (decoded['data'] as List?) ?? <dynamic>[];
      return List<Map<String, dynamic>>.from(list);
    }
    throw Exception('Get saved screens failed (${res.statusCode}): ${res.body}');
  }

  // Auth-optional: fetch a screen by slug
  Future<Map<String, dynamic>?> getScreenBySlug(
    BuildContext context,
    String slug,
  ) async {
    final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
    final token = auth.idToken ?? '';
    final uri = Uri.parse('$baseUrl/api/v1/screen/$slug');
    final headers = <String, String>{};
    if (token.isNotEmpty) headers['Authorization'] = 'Bearer $token';
    final res = await http.get(uri, headers: headers);
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      if (decoded is Map && decoded.containsKey('data')) {
        return Map<String, dynamic>.from(decoded['data']);
      }
      return Map<String, dynamic>.from(decoded as Map<String, dynamic>);
    }
    return null;
  }

  Future<bool> editScreen({
    required BuildContext context,
    required String title,
    required String description,
    required String screenQuery,
  }) async {
    final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
    final token = auth.idToken ?? '';
    final uri = Uri.parse('$baseUrl/api/v1/screen/edit');
    final res = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'title': title,
        'description': description,
        'screen_query': screenQuery,
      }),
    );

    if (res.statusCode == 200) return true;
    throw Exception('Edit screen failed (${res.statusCode}): ${res.body}');
  }

  Future<bool> deleteScreen({
    required BuildContext context,
    required String screenQuery,
  }) async {
    final auth = Provider.of<AuthProviderSignIn>(context, listen: false);
    final token = auth.idToken ?? '';
    final uri = Uri.parse('$baseUrl/api/v1/screen/delete');
    final request = http.Request('DELETE', uri)
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      })
      ..body = jsonEncode({'screen_query': screenQuery});
    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode == 200) return true;
    throw Exception('Delete screen failed (${res.statusCode}): ${res.body}');
  }
}
