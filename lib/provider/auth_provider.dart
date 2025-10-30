import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import '../services/profile_image_cache.dart';

class AuthProviderSignIn extends ChangeNotifier {
  // --- Auto-refresh token logic ---
  Duration _refreshBuffer = const Duration(
    minutes: 5,
  ); // refresh 5 min before expiry
  // Token expiry is computed on demand; we don't keep an unused field.
  bool _autoRefreshStarted = false;

  void startAutoRefresh() {
    if (_autoRefreshStarted) return;
    _autoRefreshStarted = true;
    _scheduleTokenRefresh();
  }

  void _scheduleTokenRefresh() async {
    if (_idToken == null) return;
    try {
      final parts = _idToken!.split('.');
      if (parts.length != 3) return;
      final payload = parts[1];
      final normalized = base64.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final exp = RegExp(r'"exp":(\d+)').firstMatch(decoded)?.group(1);
      if (exp == null) return;
  final expiry = DateTime.fromMillisecondsSinceEpoch(int.parse(exp) * 1000);
      final now = DateTime.now();
      final refreshAt = expiry.subtract(_refreshBuffer);
      final delay = refreshAt.difference(now);
      if (delay.isNegative) {
        await _refreshIdToken();
      } else {
        Future.delayed(delay, () async {
          await _refreshIdToken();
        });
      }
    } catch (_) {}
  }

  Future<void> _refreshIdToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final freshToken = await user.getIdToken(true);
    if (freshToken != null && freshToken != _idToken) {
      _idToken = freshToken;
      notifyListeners();
    }
    // Schedule next refresh
    _scheduleTokenRefresh();
  }

  // Fetch user info and preferred columns from backend (login API)
  DateTime? _premiumExpiryDate;
  DateTime? get premiumExpiryDate => _premiumExpiryDate;

  Future<void> fetchUserInfoAndPreferredColumns({
    required String baseUrl,
  }) async {
    if (idToken == null) return;
    try {
      final response = await http.post(
        Uri.parse(
          "$baseUrl/api/v1/auth/login?t=${DateTime.now().millisecondsSinceEpoch}",
        ),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $idToken",
        },
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> userInfo = response.body.isNotEmpty
            ? Map<String, dynamic>.from(jsonDecode(response.body))
            : {};
        if (userInfo['preferred_columns'] != null) {
          setPreferredColumns(List<String>.from(userInfo['preferred_columns']));
        }
        if (userInfo['credits'] != null) {
          _credits = userInfo['credits'];
        }
        if (userInfo['premium_expiry_date'] != null) {
          _premiumExpiryDate = DateTime.tryParse(
            userInfo['premium_expiry_date'],
          );
        }
        notifyListeners();
      }
    } catch (e) {
      print('Error fetching user info and preferred columns: $e');
    }
  }

  int _credits = 0;
  int get credits => _credits;

  // Deprecated: credits now come from login API
  Future<void> fetchCredits({required String baseUrl}) async {
    await fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);
  }

  List<String>? _preferredColumns;
  List<String>? get preferredColumns => _preferredColumns;

  void setPreferredColumns(List<String> columns) {
    _preferredColumns = columns;
    notifyListeners();
  }

  // Checks if the cached Firebase ID token is expired
  bool get isTokenExpired {
    if (_idToken == null || _idToken!.isEmpty) return true;
    try {
      final parts = _idToken!.split('.');
      if (parts.length != 3) return true;
      final payload = parts[1];
      final normalized = base64.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final exp = RegExp(r'"exp":(\d+)').firstMatch(decoded)?.group(1);
      if (exp == null) return true;
      final expiry = DateTime.fromMillisecondsSinceEpoch(int.parse(exp) * 1000);
      return DateTime.now().isAfter(expiry);
    } catch (_) {
      return true;
    }
  }

  // No need to restore tokens from cache; use Firebase Auth persistence

  String? get uid => FirebaseAuth.instance.currentUser?.uid;
  String? _idToken;
  String? get idToken => _idToken;
  bool _initialized = false;
  bool get isInitialized => _initialized;
  // Always get fresh token from Firebase Auth
  Future<String?> getFreshIdToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // mark initialized even if there's no logged-in user so listeners
      // (like the router) can react after the initial check completes
      if (!_initialized) {
        _initialized = true;
        notifyListeners();
      }
      return null;
    }
    // Force refresh to ensure validity when the tab wakes up from sleep
    final fresh = await user.getIdToken(true);
    if (fresh != null && fresh.isNotEmpty && fresh != _idToken) {
      _idToken = fresh;
      notifyListeners();
      // make sure auto-refresh continues after a manual refresh
      startAutoRefresh();
    }
    // Mark provider initialized (we attempted fetching token)
    if (!_initialized) {
      _initialized = true;
      notifyListeners();
    }
    return fresh;
  }

  // Call this to check and clear if token expired
  void checkAndClearIfExpired() {
    if (isTokenExpired) {
      clear();
    }
  }

  String? _email;
  String? get email => _email;

  String? _displayName;
  String? get displayName => _displayName;

  String? _photoUrl;
  String? get photoUrl => _photoUrl;

  // Set user info after login
  void setUser({
    required String idToken,
    String? email,
    String? displayName,
    String? photoUrl,
    int? credits,
  }) {
    _idToken = idToken;
    _email = email;
    _displayName = displayName;
    _photoUrl = photoUrl;
    if (credits != null) {
      _credits = credits;
    }
    // mark initialized when user is explicitly set
    if (!_initialized) _initialized = true;
    notifyListeners();
    startAutoRefresh();
  }

  // No need to save tokens to cache

  Future<void> signOut() async {
    try {
      // Set Firebase Auth persistence to none so session is not restored on reload
      await FirebaseAuth.instance.setPersistence(Persistence.NONE);

      // Sign out from Google
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();

      // Sign out from Firebase
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      print('Error during sign out: $e');
    } finally {
      // Always clear local state and cache
      clear();
    }
  }

  // Returns the profile image bytes, using cache if available
  Future<Uint8List?> getProfileImageBytes() async {
    if (_photoUrl == null) return null;
    final cached = ProfileImageCache.get(_photoUrl!);
    if (cached != null) return cached;
    try {
      final res = await http.get(Uri.parse(_photoUrl!));
      if (res.statusCode == 200) {
        ProfileImageCache.set(_photoUrl!, res.bodyBytes);
        return res.bodyBytes;
      }
    } catch (_) {}
    return null;
  }

  void clear() {
    if (_photoUrl != null) {
      ProfileImageCache.remove(_photoUrl!);
    }
    _idToken = null;
    _email = null;
    _displayName = null;
    _photoUrl = null;
    notifyListeners();
  }

  // No need to clear cache for tokens
}
