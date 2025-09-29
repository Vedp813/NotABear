import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:provider/provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'constants/app_theme.dart';
import 'config.dart';
import 'provider/auth_provider.dart';
import 'screens/main_page.dart';
import 'screens/SignIn/google_signin_screen.dart';
import 'screens/SavedTable/saved_table_detail_screen.dart';
import 'screens/payments_screen.dart';
import 'screens/Signals/signals.dart';

/// ---------- ROUTE MODEL ----------
class AppRoutePath {
  final String? slug;
  final bool isLogin;
  final bool isHome;
  final bool isPayments;
  final bool isSignals;

  AppRoutePath.home()
      : slug = null,
        isLogin = false,
        isHome = true,
        isPayments = false,
        isSignals = false;
  AppRoutePath.login()
      : slug = null,
        isLogin = true,
        isHome = false,
        isPayments = false,
        isSignals = false;
  AppRoutePath.savedTable(this.slug)
      : isLogin = false,
        isHome = false,
        isPayments = false,
        isSignals = false;
  AppRoutePath.payments()
      : slug = null,
        isLogin = false,
        isHome = false,
        isPayments = true,
        isSignals = false;
  AppRoutePath.signals()
      : slug = null,
        isLogin = false,
        isHome = false,
        isPayments = false,
        isSignals = true;
}

class AppRouteInformationParser extends RouteInformationParser<AppRoutePath> {
  @override
  Future<AppRoutePath> parseRouteInformation(
      RouteInformation routeInformation) async {
    final loc = routeInformation.location ?? '/';
    final path = loc.startsWith('#') ? loc.substring(1) : loc; // hash strategy
    final uri = Uri.parse(path);

    if (uri.path == '/home' || uri.path == '/') return AppRoutePath.home();
    if (uri.path == '/payments') return AppRoutePath.payments();
    if (uri.path == '/signals') return AppRoutePath.signals();
    if (uri.path == '/login') return AppRoutePath.login();
    if (uri.path.startsWith('/screens/')) {
      final slug = uri.path.substring('/screens/'.length);
      return AppRoutePath.savedTable(slug);
    }
    return AppRoutePath.home();
  }

  @override
  RouteInformation restoreRouteInformation(AppRoutePath configuration) {
    if (configuration.isLogin) return const RouteInformation(location: '/login');
    if (configuration.isPayments) return const RouteInformation(location: '/payments');
    if (configuration.isSignals) return const RouteInformation(location: '/signals');
    if (configuration.slug != null) {
      return RouteInformation(location: '/screens/${configuration.slug}');
    }
    return const RouteInformation(location: '/home');
  }
}

class RootRouterDelegate extends RouterDelegate<AppRoutePath>
  with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoutePath> {
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  final AuthProviderSignIn auth;
  bool _booting = true;
  AppRoutePath _config = AppRoutePath.home();

  // NEW: remember where to go after login
  String? _returnSlug;

  RootRouterDelegate(this.auth) {
    auth.addListener(notifyListeners);
  }

  // ---------- tiny navigation helpers ----------
  void goLogin({String? returnSlug}) {
    _returnSlug = returnSlug;
    _config = AppRoutePath.login();
    notifyListeners();
  }

  void goToSaved(String slug) {
    _config = AppRoutePath.savedTable(slug);
    notifyListeners();
  }

  void goHome() {
    _config = AppRoutePath.home();
    notifyListeners();
  }

  /// Call this right after Google sign-in succeeds.
  void onUserSignedIn() {
    if ((_returnSlug ?? '').isNotEmpty) {
      final slug = _returnSlug!;
      _returnSlug = null;
      _config = AppRoutePath.savedTable(slug);
    } else {
      _config = AppRoutePath.home();
    }
    notifyListeners();
  }
  // ---------------------------------------------

  void finishBoot() {
    if (!_booting) return;
    _booting = false;
    notifyListeners();
  }

  @override
  void dispose() {
    auth.removeListener(notifyListeners);
    super.dispose();
  }

  @override
  Future<void> setNewRoutePath(AppRoutePath configuration) async {
    _config = configuration;
  }

  @override
  AppRoutePath get currentConfiguration => _config;

  @override
  Widget build(BuildContext context) {
    if (_booting) {
      return Navigator(
        key: navigatorKey,
        pages: const [MaterialPage(child: SplashScreen())],
        onPopPage: (route, result) => route.didPop(result),
      );
    }

    final loggedIn = (auth.idToken ?? '').isNotEmpty;
    final pages = <Page>[];

    if (_config.isLogin) {
      pages.add(const MaterialPage(child: GoogleSignInScreen()));
    } else if (_config.isPayments) {
      if (!loggedIn) {
        pages.add(const MaterialPage(child: GoogleSignInScreen()));
      } else {
        pages.add(const MaterialPage(child: PaymentsScreen()));
      }
    } else if (_config.isSignals) {
      if (!loggedIn) {
        pages.add(const MaterialPage(child: GoogleSignInScreen()));
      } else {
        pages.add(const MaterialPage(child: TradeIdeasScreen()));
      }
    } else if (_config.slug != null && _config.slug!.isNotEmpty) {
      pages.add(MaterialPage(child: SavedTableDetailScreen(slug: _config.slug!)));
    } else if (_config.isHome && loggedIn) {
      pages.add(const MaterialPage(child: MainPage()));
    } else {
      pages.add(const MaterialPage(child: GoogleSignInScreen()));
    }

    return Navigator(
      key: navigatorKey,
      pages: pages,
      onPopPage: (route, result) {
        if (!route.didPop(result)) return false;
        _config = AppRoutePath.home();
        notifyListeners();
        return true;
      },
    );
  }

  // Navigation helpers for new routes
  void goPayments() {
    _config = AppRoutePath.payments();
    notifyListeners();
  }
  void goSignals() {
    _config = AppRoutePath.signals();
    notifyListeners();
  }
}


/// ---------- SPLASH ----------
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
            // Logo, not rotating
            Image.asset('assets/Logo.png', width: 120, height: 120),
            const SizedBox(height: 36),
            const Text(
              'Notabear: Your wealth-hunting bear',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w400,
                fontFamily: 'Georgia', 
                letterSpacing: 0.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 6,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2196F3)), // blue accent
                backgroundColor: Colors.white24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------- ENTRY ----------
void main() {
  setUrlStrategy(const HashUrlStrategy());
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppRoot());
}

/// Provider + Router are created on frame 1. We bootstrap asynchronously,
/// but we DO NOT replace MaterialApp/router while booting.
class AppRoot extends StatefulWidget {
  const AppRoot({super.key});
  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late final AuthProviderSignIn _auth;
  late final AppRouteInformationParser _parser;
  late final RootRouterDelegate _delegate;

  @override
  void initState() {
    super.initState();
    _auth = AuthProviderSignIn();
    _parser = AppRouteInformationParser();
    _delegate = RootRouterDelegate(_auth);
    _bootstrap(); // async
  }

  Future<void> _bootstrap() async {
    // 1) Firebase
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

    // 2) Refresh token & sync backend (best-effort)
    try {
      final freshToken = await _auth.getFreshIdToken();
      if ((freshToken ?? '').isNotEmpty) {
        final resp = await http.post(
          Uri.parse("$baseUrl/api/v1/auth/login"),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $freshToken",
          },
        );
        if (resp.statusCode == 200) {
          final Map<String, dynamic> userInfo =
              resp.body.isNotEmpty ? jsonDecode(resp.body) : {};
          final user = FirebaseAuth.instance.currentUser;
          _auth.setUser(
            idToken: freshToken!,
            email: userInfo['email'] ?? user?.email,
            displayName: userInfo['display_name'] ?? user?.displayName,
            photoUrl: userInfo['photo_url'] ?? user?.photoURL,
            credits: userInfo['credits'] is int
                ? userInfo['credits']
                : int.tryParse('${userInfo['credits'] ?? ''}') ?? 0,
          );
          if (userInfo['preferred_columns'] != null) {
            _auth.setPreferredColumns(
              List<String>.from(userInfo['preferred_columns']),
            );
          }
          if (userInfo['premium_expiry_date'] != null) {
            final dt = DateTime.tryParse(userInfo['premium_expiry_date']);
            if (dt != null) {
              _auth.fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);
            }
          }
        }
      }
    } catch (_) {
      // ignore bootstrap errors
    }

    // 3) Switch router from Splash to real pages
    _delegate.finishBoot();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthProviderSignIn>.value(
      value: _auth,
      child: MaterialApp.router(
        title: 'Notabear',
        theme: createAppTheme(),
        debugShowCheckedModeBanner: false,
        routeInformationParser: _parser,
        routerDelegate: _delegate,
      ),
    );
  }
}
