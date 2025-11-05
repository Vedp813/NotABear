import 'dart:convert';

import 'package:http/http.dart' as http;

/// Service for fetching global min/max ranges for filterable fields.
class FilterService {
  final String baseUrl;
  final Map<String, String> defaultHeaders;

  const FilterService({required this.baseUrl, this.defaultHeaders = const {}});

  /// Fetches field min/max ranges from the backend.
  ///
  /// Endpoint: GET {baseUrl}/api/v1/screen/filter-fields-min-max/
  /// Expected shape:
  /// {
  ///   "status": "ok",
  ///   "data": { "field": {"min": double, "max": double}, ... }
  /// }
  Future<Map<String, Map<String, double>>> fetchFilterRanges() async {
    final uri = Uri.parse('$baseUrl/api/v1/screen/filter-fields-min-max/');
    final headers = {
      'Accept': 'application/json',
      ...defaultHeaders,
    };
    final res = await http.get(uri, headers: headers);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to fetch filter ranges: HTTP ${res.statusCode}');
    }
    final body = jsonDecode(res.body);
    if (body is! Map || body['data'] == null) {
      throw Exception('Invalid response for filter ranges');
    }
    final data = body['data'];
    final out = <String, Map<String, double>>{};
    if (data is Map) {
      data.forEach((key, value) {
        if (value is Map) {
          final min = (value['min'] is num) ? (value['min'] as num).toDouble() : null;
          final max = (value['max'] is num) ? (value['max'] as num).toDouble() : null;
          if (min != null && max != null) {
            out[key.toString()] = {'min': min, 'max': max};
          }
        }
      });
    }
    return out;
  }
}
