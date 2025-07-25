import 'package:flutter/material.dart';

class AuthProviderSignIn extends ChangeNotifier {
  String? _idToken;
  String? get idToken => _idToken;

  String? _email;
  String? get email => _email;

  String? _displayName;
  String? get displayName => _displayName;

  // Set user info & token after login
  void setUser({required String idToken, String? email, String? displayName}) {
    _idToken = idToken;
    _email = email;
    _displayName = displayName;
    notifyListeners();
  }

  void clear() {
    _idToken = null;
    _email = null;
    _displayName = null;
    notifyListeners();
  }
}
