// Removed: News tab discontinued (GET /news, /news/{slug}, POST /news/search, /news/image/{slug}). Kept commented for reference.
// import 'dart:convert';
// import 'dart:async';
// import 'package:http/http.dart' as http;
// import '../config.dart';
//
// class NewsService {
// 	const NewsService();
//
// 	/// Fetches a paginated list of news items.
// 	Future<List<Map<String, dynamic>>> getNewsList({int page = 1, int limit = 20}) async {
// 		final uri = Uri.parse('$baseUrl/api/v1/news?page=$page&limit=$limit');
// 		final resp = await http.get(uri, headers: {'Content-Type': 'application/json'}).timeout(
// 			const Duration(seconds: 10),
// 			onTimeout: () => throw TimeoutException('Failed to fetch news list'),
// 		);
// 		if (resp.statusCode != 200) {
// 			throw Exception('Failed to fetch news: ${resp.statusCode}');
// 		}
// 		final body = json.decode(resp.body) as Map<String, dynamic>;
// 		final data = body['data'] as List<dynamic>? ?? [];
// 		return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
// 	}
//
// 	/// Fetches a single news article by slug.
// 	Future<Map<String, dynamic>> getNewsBySlug(String slug) async {
// 		final uri = Uri.parse('$baseUrl/api/v1/news/$slug');
// 		final resp = await http.get(uri, headers: {'Content-Type': 'application/json'}).timeout(
// 			const Duration(seconds: 10),
// 			onTimeout: () => throw TimeoutException('Failed to fetch article'),
// 		);
// 		if (resp.statusCode != 200) {
// 			throw Exception('Failed to fetch article: ${resp.statusCode}');
// 		}
// 		final body = json.decode(resp.body) as Map<String, dynamic>;
// 		// Some endpoints return the item inside `data` array or as object; handle both
// 		if (body.containsKey('data')) {
// 			final d = body['data'];
// 			if (d is List && d.isNotEmpty) {
// 				return Map<String, dynamic>.from(d.first as Map);
// 			}
// 			if (d is Map) return Map<String, dynamic>.from(d);
// 		}
// 		// Fall back to returning the whole body
// 		return Map<String, dynamic>.from(body);
// 	}
// }
