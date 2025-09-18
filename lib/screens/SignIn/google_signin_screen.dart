import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import "../../provider/auth_provider.dart";
import "../../config.dart";
import 'dart:convert';
import '../../constants/app_theme.dart';
import 'package:screener/screens/SignIn/google_accent_button.dart';

class GoogleSignInScreen extends StatefulWidget {
  const GoogleSignInScreen({super.key});

  @override
  State<GoogleSignInScreen> createState() => _GoogleSignInScreenState();
}

class _GoogleSignInScreenState extends State<GoogleSignInScreen> {
  String? _idToken;
  String? _backendResponse;
  bool _isLoading = false;

  static const String _clientId =
      '523529661038-kkhjq3obh5ast296ddk30pag0dv6f30m.apps.googleusercontent.com';

  // Helper to parse backend user info JSON
  Map<String, dynamic> userInfoFromResponse(String body) {
    try {
      return body.isNotEmpty ? Map<String, dynamic>.from(jsonDecode(body)) : {};
    } catch (_) {
      return {};
    }
  }

  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      // On web, show a message about Google login limitations
      setState(() {
        _backendResponse = "Google login on web may be limited. Please use Chrome and allow popups.";
      });
      // Proceed with normal sign-in flow for web (will show popup)
      try {
        setState(() => _isLoading = true);
        final GoogleSignIn googleSignIn = GoogleSignIn(clientId: _clientId);
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          setState(() => _isLoading = false);
          return;
        }
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        final userCredential = await FirebaseAuth.instance.signInWithCredential(
          credential,
        );
        final token = await userCredential.user?.getIdToken();
        final response = await http.post(
          Uri.parse("$baseUrl/api/v1/auth/login"),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
        );
        if (response.statusCode == 200) {
          int credits = 0;
          Map<String, dynamic>? userInfo = response.body.isNotEmpty
              ? userInfoFromResponse(response.body)
              : null;
          if (userInfo != null && userInfo['credits'] != null) {
            credits = userInfo['credits'] is int
                ? userInfo['credits']
                : int.tryParse(userInfo['credits'].toString()) ?? 0;
          }
          final authProvider = context.read<AuthProviderSignIn>();
          authProvider.setUser(
            idToken: token ?? '',
            email: userCredential.user?.email,
            displayName: userCredential.user?.displayName,
            photoUrl: userCredential.user?.photoURL,
            credits: credits,
          );
          if (userInfo != null && userInfo['preferred_columns'] != null) {
            authProvider.setPreferredColumns(
              List<String>.from(userInfo['preferred_columns']),
            );
          }
          if (!mounted) return;
          setState(() => _isLoading = false);
          // Navigation is now handled by RouterDelegate via Provider state
        } else {
          await FirebaseAuth.instance.signOut();
          await googleSignIn.signOut();
          setState(() {
            _backendResponse =
                "Login failed: ${response.statusCode} ${response.reasonPhrase}";
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Login failed: ${response.statusCode} ${response.reasonPhrase}',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        print("Sign-in failed: $e");
        setState(() {
          _backendResponse = "Error: $e";
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sign-in failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      // ...existing mobile/desktop sign-in code...
      try {
        setState(() => _isLoading = true);
        final GoogleSignIn googleSignIn = GoogleSignIn(clientId: _clientId);
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          setState(() => _isLoading = false);
          return;
        }
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        final userCredential = await FirebaseAuth.instance.signInWithCredential(
          credential,
        );
        final token = await userCredential.user?.getIdToken();
        final response = await http.post(
          Uri.parse("$baseUrl/api/v1/auth/login"),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
        );
        if (response.statusCode == 200) {
          int credits = 0;
          Map<String, dynamic>? userInfo = response.body.isNotEmpty
              ? userInfoFromResponse(response.body)
              : null;
          if (userInfo != null && userInfo['credits'] != null) {
            credits = userInfo['credits'] is int
                ? userInfo['credits']
                : int.tryParse(userInfo['credits'].toString()) ?? 0;
          }
          final authProvider = context.read<AuthProviderSignIn>();
          authProvider.setUser(
            idToken: token ?? '',
            email: userCredential.user?.email,
            displayName: userCredential.user?.displayName,
            photoUrl: userCredential.user?.photoURL,
            credits: credits,
          );
          if (userInfo != null && userInfo['preferred_columns'] != null) {
            authProvider.setPreferredColumns(
              List<String>.from(userInfo['preferred_columns']),
            );
          }
          if (!mounted) return;
          setState(() => _isLoading = false);
          // Navigation is now handled by RouterDelegate via Provider state
        } else {
          await FirebaseAuth.instance.signOut();
          await googleSignIn.signOut();
          setState(() {
            _backendResponse =
                "Login failed: ${response.statusCode} ${response.reasonPhrase}";
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Login failed: ${response.statusCode} ${response.reasonPhrase}',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        print("Sign-in failed: $e");
        setState(() {
          _backendResponse = "Error: $e";
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sign-in failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalMargin = screenWidth < 500 ? 16.0 : 0.0;
    if (_isLoading) {
      // Show loading screen with logo and tagline
      return Scaffold(
        backgroundColor: const Color(0xFF181818),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/Logo.png', width: 120, height: 120),
              const SizedBox(height: 24),
              const Text(
                'Notabear: Your wealth-hunting bear',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFF181818),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
          child: Container(
            width: 400,
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            decoration: BoxDecoration(
              color: const Color(0xFF232323),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 18),
                Image.asset('assets/Logo.png', width: 160, height: 160),
                const SizedBox(height: 18),
                Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                        color: Colors.white,
                      ),
                      children: [
                        const TextSpan(text: 'Welcome to '),
                        TextSpan(
                          text: 'Notabear',
                          style: TextStyle(color: AppColors.accent),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your wealth-hunting bear',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: GoogleAccentButton(onPressed: signInWithGoogle),
                ),
                if (kIsWeb && _backendResponse != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Text(
                      _backendResponse!,
                      style: const TextStyle(color: Colors.redAccent),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
