import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProviderSignIn extends ChangeNotifier {
  String? get uid => FirebaseAuth.instance.currentUser?.uid;
  String? _idToken;
  String? get idToken => _idToken;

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
  }) {
    _idToken = idToken;
    _email = email;
    _displayName = displayName;
    _photoUrl = photoUrl;
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      // Sign out from Google
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();

      // Sign out from Firebase
      await FirebaseAuth.instance.signOut();

      // Clear local state
      clear();
    } catch (e) {
      print('Error during sign out: $e');
      // Still clear local state even if remote sign out fails
      clear();
    }
  }

  void clear() {
    _idToken = null;
    _email = null;
    _displayName = null;
    _photoUrl = null;
    notifyListeners();
  }
}
