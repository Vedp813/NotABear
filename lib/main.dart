import 'package:flutter/material.dart';
import 'package:screener/config.dart';
import '../screens/google_signin_screen.dart';
import 'package:firebase_core/firebase_core.dart';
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
  await authProvider.restoreFromCache();
  // Always fetch latest credits after restoring from cache
  if (authProvider.idToken != null && authProvider.idToken!.isNotEmpty) {
    await authProvider.fetchCredits(baseUrl: baseUrl);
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
      title: 'Stock Screener',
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
