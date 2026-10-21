import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/header_meta.dart';

/// A service class to interact with the Stock Screener API.
class ScreenerService {
  /// Fetch paginated stock data from the screener API with the given query, page, and limit.
  Future<Map<String, dynamic>> fetchStockDataPaginated({
    required String query,
    required int page,
    required int limit,
  }) async {
    final url = Uri.parse(screenerUrl);
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token.isNotEmpty) headers['Authorization'] = 'Bearer $token';
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({'query': query, 'page': page, 'limit': limit}),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data is Map && data.containsKey('data')) {
        return Map<String, dynamic>.from(data);
      } else {
        throw Exception(
          'Unexpected response format: [31m${response.body}[0m',
        );
      }
    } else {
      throw Exception(
        'Failed to load stock data. Status code: ${response.statusCode}, body: ${response.body}',
      );
    }
  }

  /// Save table to backend with title, description, and query
  Future<bool> saveTable({
    required String title,
    required String description,
    required String screenQuery,
    required List<String> columns,
    required String uid,
    required String timestamp,
  }) async {
    final url = Uri.parse('$screenerUrl/api/v1/screen/save');
    final payload = {
      'title': title,
      'description': description,
      'screen_query': screenQuery,
      'columns': withoutRemovedColumns(columns),
      'uid': uid,
      'timestamp': timestamp,
    };
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token.isNotEmpty) headers['Authorization'] = 'Bearer $token';
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) {
      // Throw a detailed error so UI can extract and show the backend message
      throw Exception(
        'SaveTable error: status=${response.statusCode}, body=${response.body}',
      );
    }
    return response.statusCode == 200;
  }

  final String screenerUrl;
  final String token;

  ScreenerService({required this.screenerUrl, required this.token});

  /// Fetch stock data from the screener API with the given query.
  Future<List<Map<String, dynamic>>> fetchStockData({
    required String query,
  }) async {
    final url = Uri.parse(screenerUrl);
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token.isNotEmpty) headers['Authorization'] = 'Bearer $token';
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({'query': query}),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data is Map && data.containsKey('data')) {
        return List<Map<String, dynamic>>.from(data['data']);
      } else {
        throw Exception('Unexpected response format: ${response.body}');
      }
    } else {
      throw Exception(
        'Failed to load stock data. Status code: ${response.statusCode}, body: ${response.body}',
      );
    }
  }

  /// Send chat query to backend with columns and lastQuery
  Future<String> sendChatQuery({
    required String query,
    required List<String> columns,
    required String lastQuery,
  }) async {
    final url = Uri.parse('$screenerUrl/api/v1/chat/query');
    final payload = {
      'query': query,
      'columns': columns,
      'last_query': lastQuery,
    };
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(payload),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['response']?.toString() ?? '';
    } else {
      throw Exception(
        'Chat query failed: ${response.statusCode} ${response.body}',
      );
    }
  }
}
