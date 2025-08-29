import 'dart:convert';
import 'package:http/http.dart' as http;

class UserService {
  final String baseUrl;
  final String token;

  UserService({required this.baseUrl, required this.token});

  Future<int> fetchCredits(String uid) async {
    final url = Uri.parse('$baseUrl/api/v1/user/credits?uid=$uid');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['credits'] ?? 0;
    } else {
      throw Exception('Failed to fetch credits');
    }
  }
}
