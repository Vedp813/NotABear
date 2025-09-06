import 'package:flutter/material.dart';
import 'package:screener/config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../screens/google_signin_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import "provider/auth_provider.dart";
import '../screens/home_screen.dart';
import 'constants/app_theme.dart';
import '../screens/saved_tables_screens.dart';
import '../screens/payments_screen.dart';
import '../screens/main_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAYnANbH0PHSRaW0QbXLNuMSd4uUYwOwps",
        authDomain: "screener-backend-298af.firebaseapp.com",
        projectId: "screener-backend-298af",
        storageBucket: "screener-backend-298af.firebasestorage.app",
        messagingSenderId: "523529661038",
        appId: "1:523529661038:web:07a68e74615a7e526f147f",
      ),
    );
  } else {
    await Firebase.initializeApp(); // Use native config for Android/iOS
  }
  final authProvider = AuthProviderSignIn();
  // Try to get a fresh token from Firebase Auth
  final freshToken = await authProvider.getFreshIdToken();
  if (freshToken != null && freshToken.isNotEmpty) {
    // Call login API with fresh token to get user info
    final response = await http.post(
      Uri.parse("$baseUrl/api/v1/auth/login"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $freshToken",
      },
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> userInfo = response.body.isNotEmpty
          ? Map<String, dynamic>.from(jsonDecode(response.body))
          : {};
      final firebaseUser = FirebaseAuth.instance.currentUser;
      authProvider.setUser(
        idToken: freshToken,
        email: userInfo['email'] ?? firebaseUser?.email,
        displayName: userInfo['display_name'] ?? firebaseUser?.displayName,
        photoUrl: userInfo['photo_url'] ?? firebaseUser?.photoURL,
        credits: userInfo['credits'] is int
            ? userInfo['credits']
            : int.tryParse(userInfo['credits']?.toString() ?? '') ?? 0,
      );
      if (userInfo['preferred_columns'] != null) {
        authProvider.setPreferredColumns(
          List<String>.from(userInfo['preferred_columns']),
        );
      }
      if (userInfo['premium_expiry_date'] != null) {
        final premiumDate = DateTime.tryParse(userInfo['premium_expiry_date']);
        if (premiumDate != null) {
          // Use a public setter or method if available, otherwise add one
          authProvider.fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);
        }
      }
    }
  }
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => authProvider)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DalalStreet.ai',
      theme: createAppTheme(),
      debugShowCheckedModeBanner: false,
      home: Consumer<AuthProviderSignIn>(
        builder: (context, auth, _) {
          if (auth.idToken != null && auth.idToken!.isNotEmpty) {
            return const MainPage();
          } else {
            return const GoogleSignInScreen();
          }
        },
      ),
    );
  }
}
