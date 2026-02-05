import 'dart:async';
import 'package:http/http.dart' as http;

/// Default timeout duration for all HTTP requests
const Duration _defaultTimeout = Duration(seconds: 10);

/// HTTP client with automatic timeout handling
class HttpHelper {
  /// GET request with timeout
  static Future<http.Response> get(
    Uri url, {
    Map<String, String>? headers,
    Duration timeout = _defaultTimeout,
  }) async {
    return http.get(url, headers: headers).timeout(
      timeout,
      onTimeout: () => throw TimeoutException('Request timed out'),
    );
  }

  /// POST request with timeout
  static Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Duration timeout = _defaultTimeout,
  }) async {
    return http.post(url, headers: headers, body: body).timeout(
      timeout,
      onTimeout: () => throw TimeoutException('Request timed out'),
    );
  }

  /// PUT request with timeout
  static Future<http.Response> put(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Duration timeout = _defaultTimeout,
  }) async {
    return http.put(url, headers: headers, body: body).timeout(
      timeout,
      onTimeout: () => throw TimeoutException('Request timed out'),
    );
  }

  /// DELETE request with timeout
  static Future<http.Response> delete(
    Uri url, {
    Map<String, String>? headers,
    Duration timeout = _defaultTimeout,
  }) async {
    return http.delete(url, headers: headers).timeout(
      timeout,
      onTimeout: () => throw TimeoutException('Request timed out'),
    );
  }
}
