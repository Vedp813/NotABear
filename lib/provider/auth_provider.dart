import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
// import '../services/user_service.dart';

class AuthProviderSignIn extends ChangeNotifier {
  // Fetch user info and preferred columns from backend (login API)
  DateTime? _premiumExpiryDate;
  DateTime? get premiumExpiryDate => _premiumExpiryDate;

  Future<void> fetchUserInfoAndPreferredColumns({
    required String baseUrl,
  }) async {
    if (idToken == null) return;
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/v1/auth/login"),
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

  // Restore user info from cache on app startup
  Future<void> restoreFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    _idToken = prefs.getString('auth_idToken');
    _email = prefs.getString('auth_email');
    _displayName = prefs.getString('auth_displayName');
    _photoUrl = prefs.getString('auth_photoUrl');
    _credits = prefs.getInt('auth_credits') ?? 0;
    // If any critical info is missing, force logout
    if (_idToken == null ||
        _idToken!.isEmpty ||
        _email == null ||
        _email!.isEmpty ||
        _displayName == null ||
        _displayName!.isEmpty) {
      clear();
    } else {
      notifyListeners();
    }
  }

  String? get uid => FirebaseAuth.instance.currentUser?.uid;
  String? _idToken;
  String? get idToken => _idToken;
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

  // Set user info & token after login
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
    // Save to cache
    _saveToCache();
    notifyListeners();
  }

  // I didnt want you to fetch the data and store them in Shared preference like cache
  Future<void> _saveToCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_idToken', _idToken ?? '');
    await prefs.setString('auth_email', _email ?? '');
    await prefs.setString('auth_displayName', _displayName ?? '');
    await prefs.setString('auth_photoUrl', _photoUrl ?? '');
    await prefs.setInt('auth_credits', _credits);
  }

  Future<void> signOut() async {
    try {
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

  void clear() {
    _idToken = null;
    _email = null;
    _displayName = null;
    _photoUrl = null;
    // Remove from cache
    _clearCache();
    notifyListeners();
  }

  Future<void> _clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_idToken');
    await prefs.remove('auth_email');
    await prefs.remove('auth_displayName');
    await prefs.remove('auth_photoUrl');
    await prefs.remove('auth_credits');
  }
}
