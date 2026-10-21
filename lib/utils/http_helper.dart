import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config.dart';

/// Backend is on Render's free tier: it sleeps after 15 min idle and the
/// first request can take 30–60 s, so every timeout must be at least this.
const Duration kApiTimeout = Duration(seconds: 90);

/// Default timeout duration for all HTTP requests
// const Duration _defaultTimeout = Duration(seconds: 10);
const Duration _defaultTimeout = kApiTimeout;

/// True while the backend is waking from sleep; drives the app-wide banner.
final ValueNotifier<bool> serverWaking = ValueNotifier<bool>(false);

/// Ping GET /health/ to wake the backend. Shows the banner only if the
/// ping is slow (i.e. the server was actually asleep).
// ponytail: only covers the launch wake-up; a server that falls asleep while the tab stays open won't show the banner.
Future<void> wakeServer() async {
  final slow = Timer(const Duration(seconds: 3), () => serverWaking.value = true);
  try {
    await http.get(Uri.parse('$baseUrl/api/v1/health/')).timeout(kApiTimeout);
  } catch (_) {
    // best-effort
  } finally {
    slow.cancel();
    serverWaking.value = false;
  }
}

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
