import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:screener/config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../screens/SignIn/google_signin_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import "provider/auth_provider.dart";
import 'constants/app_theme.dart';
import '../screens/main_page.dart';
import '../screens/SavedTable/saved_table_detail_screen.dart';

// --- Custom Route Information ---
class AppRoutePath {
  final String? slug;
  final bool isLogin;
  AppRoutePath.home()
      : slug = null,
        isLogin = false;
  AppRoutePath.login()
      : slug = null,
        isLogin = true;
  AppRoutePath.savedTable(this.slug) : isLogin = false;
}

class AppRouteInformationParser extends RouteInformationParser<AppRoutePath> {
  @override
  Future<AppRoutePath> parseRouteInformation(RouteInformation routeInformation) async {
  final location = routeInformation.location;
    // Remove leading hash if present
    String path = location.startsWith('#') ? location.substring(1) : location;
    final uri = Uri.parse(path);

    if (uri.path.startsWith('/screens/')) {
      final slug = uri.path.substring('/screens/'.length);
      return AppRoutePath.savedTable(slug);
    }
    if (uri.path == '/login') {
      return AppRoutePath.login();
    }
    return AppRoutePath.home();
  }

  @override
  RouteInformation restoreRouteInformation(AppRoutePath configuration) {
    if (configuration.isLogin) {
      return const RouteInformation(location: '/login');
    }
    if (configuration.slug != null) {
      return RouteInformation(location: '/screens/${configuration.slug}');
    }
    return const RouteInformation(location: '/');
  }
}

class AppRouterDelegate extends RouterDelegate<AppRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoutePath> {
  final GlobalKey<NavigatorState> navigatorKey;
  final AuthProviderSignIn authProvider;
  String? slug;
  bool isLogin = false;

  AppRouterDelegate(this.authProvider) : navigatorKey = GlobalKey<NavigatorState>() {
    authProvider.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    authProvider.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  AppRoutePath get currentConfiguration {
    if (isLogin) return AppRoutePath.login();
    if (slug != null) return AppRoutePath.savedTable(slug);
    return AppRoutePath.home();
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      pages: [
        if (isLogin)
          const MaterialPage(child: GoogleSignInScreen())
        else if (slug != null && slug!.isNotEmpty)
          MaterialPage(child: SavedTableDetailScreen(slug: slug!))
        else if (authProvider.idToken != null && authProvider.idToken!.isNotEmpty)
          const MaterialPage(child: MainPage())
        else
          const MaterialPage(child: GoogleSignInScreen()),
      ],
      onPopPage: (route, result) {
        if (!route.didPop(result)) {
          return false;
        }
        slug = null;
        isLogin = false;
        notifyListeners();
        return true;
      },
    );
  }

  @override
  Future<void> setNewRoutePath(AppRoutePath configuration) async {
    if (configuration.isLogin) {
      isLogin = true;
      slug = null;
    } else if (configuration.slug != null) {
      slug = configuration.slug;
      isLogin = false;
    } else {
      slug = null;
      isLogin = false;
    }
    notifyListeners();
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181818),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated spinning logo
            SizedBox(
              width: 64,
              height: 64,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(seconds: 1),
                curve: Curves.linear,
                builder: (context, value, child) {
                  return Transform.rotate(
                    angle: value * 6.28319, // 2*pi radians
                    child: child,
                  );
                },
                onEnd: () {},
                child: Image.asset('assets/Logo.png', width: 120, height: 120),
              ),
            ),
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
          ],
        ),
      ),
    );
  }
}

void main() {
  setUrlStrategy(const HashUrlStrategy());
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppLoader());
}

class AppLoader extends StatefulWidget {
  const AppLoader({super.key});

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> {
  bool _initialized = false;
  late AuthProviderSignIn _authProvider;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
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
      await Firebase.initializeApp();
    }
    _authProvider = AuthProviderSignIn();
    final freshToken = await _authProvider.getFreshIdToken();
    if (freshToken != null && freshToken.isNotEmpty) {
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
        _authProvider.setUser(
          idToken: freshToken,
          email: userInfo['email'] ?? firebaseUser?.email,
          displayName: userInfo['display_name'] ?? firebaseUser?.displayName,
          photoUrl: userInfo['photo_url'] ?? firebaseUser?.photoURL,
          credits: userInfo['credits'] is int
              ? userInfo['credits']
              : int.tryParse(userInfo['credits']?.toString() ?? '') ?? 0,
        );
        if (userInfo['preferred_columns'] != null) {
          _authProvider.setPreferredColumns(
            List<String>.from(userInfo['preferred_columns']),
          );
        }
        if (userInfo['premium_expiry_date'] != null) {
          final premiumDate = DateTime.tryParse(
            userInfo['premium_expiry_date'],
          );
          if (premiumDate != null) {
            _authProvider.fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);
          }
        }
      }
    }
    setState(() {
      _initialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      // Only show splash, do NOT provide AuthProviderSignIn yet
      return MyApp(initialized: false);
    }
    // Provide AuthProviderSignIn only after initialization
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => _authProvider)],
      child: MyApp(initialized: true),
    );
  }
}

class MyApp extends StatelessWidget {
  final bool initialized;
  const MyApp({super.key, required this.initialized});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProviderSignIn>(context, listen: false);
    return MaterialApp.router(
      title: 'Notabear',
      theme: createAppTheme(),
      debugShowCheckedModeBanner: false,
      routeInformationParser: AppRouteInformationParser(),
      routerDelegate: initialized
          ? AppRouterDelegate(authProvider)
          : _SplashRouterDelegate(),
    );
  }
}

class _SplashRouterDelegate extends RouterDelegate<AppRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoutePath> {
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  AppRoutePath get currentConfiguration => AppRoutePath.home();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      pages: [
        const MaterialPage(child: SplashScreen()),
      ],
      onPopPage: (route, result) => route.didPop(result),
    );
  }

  @override
  Future<void> setNewRoutePath(AppRoutePath configuration) async {}
}
