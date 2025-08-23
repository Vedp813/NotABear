import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import "../provider/auth_provider.dart";
import '../screens/home_screen.dart';
import "../config.dart";

class GoogleSignInScreen extends StatefulWidget {
  const GoogleSignInScreen({super.key});

  @override
  State<GoogleSignInScreen> createState() => _GoogleSignInScreenState();
}

class _GoogleSignInScreenState extends State<GoogleSignInScreen> {
  String? _idToken;
  String? _backendResponse;

  static const String _clientId =
      '523529661038-kkhjq3obh5ast296ddk30pag0dv6f30m.apps.googleusercontent.com';

  Future<void> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(clientId: _clientId);

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) return; // User cancelled

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      final token = await userCredential.user?.getIdToken();

      // Set user token and info in provider
      final authProvider = context.read<AuthProviderSignIn>();
      authProvider.setUser(
        idToken: token ?? '',
        email: userCredential.user?.email,
        displayName: userCredential.user?.displayName,
        photoUrl: userCredential.user?.photoURL,
      );

      final response = await http.post(
        Uri.parse("$baseUrl/api/v1/auth/login"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        // Navigate to HomePage after successful login
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        // Handle backend error if needed
        print('Backend login failed: ${response.body}');
      }
    } catch (e) {
      print("Sign-in failed: $e");
      setState(() => _backendResponse = "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Google Sign-In")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.login),
              label: const Text("Sign in with Google"),
              onPressed: signInWithGoogle,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 20),
            if (_idToken != null) ...[
              const Text(
                "Firebase ID Token:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SelectableText(_idToken!, style: const TextStyle(fontSize: 12)),
            ],
            const SizedBox(height: 20),
            if (_backendResponse != null) ...[
              const Text(
                "Backend Response:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SelectableText(_backendResponse!),
            ],
          ],
        ),
      ),
    );
  }
}
