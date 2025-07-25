import 'dart:convert';
import 'package:http/http.dart' as http;

/// A service class to interact with the Stock Screener API.
class ScreenerService {
  final String screenerUrl;
  final String token;

  ScreenerService({required this.screenerUrl, required this.token});

  /// Fetch stock data from the screener API with the given query.
  Future<List<Map<String, dynamic>>> fetchStockData({
    required String query,
  }) async {
    final url = Uri.parse(screenerUrl);

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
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
}
