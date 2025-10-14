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
// payments and signals are now shown inside MainPage so the direct imports
// here are no longer needed.

/// ---------- ROUTE MODEL ----------
class AppRoutePath {
  final String? slug;
  final bool isLogin;
  final bool isHome;
  final bool isPayments;
  final bool isSignals;
  final bool isOrderHistory;
  final bool isLegalSupport;
  final bool isScreensList;
  // no per-signal id routing; signals is a list page only

  AppRoutePath.home()
      : slug = null,
        isLogin = false,
        isHome = true,
        isPayments = false,
        isSignals = false,
        isOrderHistory = false,
        isLegalSupport = false,
    isScreensList = false;
  AppRoutePath.screensList()
      : slug = null,
        isLogin = false,
        isHome = false,
        isPayments = false,
        isSignals = false,
        isOrderHistory = false,
        isLegalSupport = false,
  isScreensList = true;
  // removed signalDetail route (no id in URL)
  AppRoutePath.login()
      : slug = null,
        isLogin = true,
        isHome = false,
        isPayments = false,
        isSignals = false,
        isOrderHistory = false,
        isLegalSupport = false,
  isScreensList = false;
  AppRoutePath.savedTable(this.slug)
      : isLogin = false,
        isHome = false,
        isPayments = false,
        isSignals = false,
        isOrderHistory = false,
        isLegalSupport = false,
  isScreensList = false;
  AppRoutePath.payments()
      : slug = null,
        isLogin = false,
        isHome = false,
        isPayments = true,
        isSignals = false,
        isOrderHistory = false,
        isLegalSupport = false,
  isScreensList = false;
  AppRoutePath.signals()
      : slug = null,
        isLogin = false,
        isHome = false,
        isPayments = false,
        isSignals = true,
        isOrderHistory = false,
        isLegalSupport = false,
  isScreensList = false;
  AppRoutePath.orderHistory()
      : slug = null,
        isLogin = false,
        isHome = false,
        isPayments = false,
        isSignals = false,
        isOrderHistory = true,
        isLegalSupport = false,
  isScreensList = false;
  AppRoutePath.legalSupport()
      : slug = null,
        isLogin = false,
        isHome = false,
        isPayments = false,
        isSignals = false,
        isOrderHistory = false,
        isLegalSupport = true,
  isScreensList = false;
}

class AppRouteInformationParser extends RouteInformationParser<AppRoutePath> {
  @override
  Future<AppRoutePath> parseRouteInformation(
      RouteInformation routeInformation) async {
  final rawLoc = routeInformation.location;
  // routeInformation.location can be either a path ('/screens') or an
  // absolute URL ('http://localhost:9000/screens/...') depending on the
  // platform and provider. Parse as a URI and use its path component so
  // route matching works reliably.
  final uri = Uri.parse(rawLoc);
  final path = uri.path.isEmpty ? '/' : uri.path;

    // Treat '/home' as the explicit home page. Map the root '/' (and '/login') to the login page.
    if (path == '/home') return AppRoutePath.home();
    if (path == '/' || path == '/login') return AppRoutePath.login();
    if (path == '/payments') return AppRoutePath.payments();
    if (path == '/order-history') return AppRoutePath.orderHistory();
    if (path == '/legal-support') return AppRoutePath.legalSupport();
    if (path == '/signals') return AppRoutePath.signals();
    if (path == '/screens') return AppRoutePath.screensList();
    if (path == '/login') return AppRoutePath.login();
    if (path.startsWith('/screens/')) {
      final slug = path.substring('/screens/'.length);
      return AppRoutePath.savedTable(slug);
    }
    return AppRoutePath.home();
  }

  @override
  RouteInformation restoreRouteInformation(AppRoutePath configuration) {
  // When the app is on the login route, restore the root path '/'
  if (configuration.isLogin) return const RouteInformation(location: '/');
    if (configuration.isPayments) return const RouteInformation(location: '/payments');
  if (configuration.isOrderHistory) return const RouteInformation(location: '/order-history');
  if (configuration.isLegalSupport) return const RouteInformation(location: '/legal-support');
  if (configuration.isSignals) return const RouteInformation(location: '/signals');
  if (configuration.isScreensList) return const RouteInformation(location: '/screens');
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
  // Start the router on the login route by default so the browser shows '/'.
  // The delegate will navigate to home after sign-in or when a different
  // path is supplied by the OS/browser.
  AppRoutePath _config = AppRoutePath.login();

  // NEW: remember where to go after login
  String? _returnSlug;

  RootRouterDelegate(this.auth) {
    // Listen to auth changes and update route accordingly so the browser URL
    // stays in sync when the user signs in or out.
    auth.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    final loggedIn = (auth.idToken ?? '').isNotEmpty;
    // If the user signed out, push them to the login route (and update URL).
    if (!loggedIn) {
      if (!_config.isLogin) {
        _config = AppRoutePath.login();
        notifyListeners();
      }
      return;
    }
    // If the user signed in and we're on the login screen, move to home.
    if (_config.isLogin) {
      _config = AppRoutePath.home();
      notifyListeners();
    }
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

  void goToScreens() {
    _config = AppRoutePath.screensList();
    notifyListeners();
  }

  /// Navigate to the screens list and clear any extra navigator entries that
  /// may have been pushed directly (fallback Navigator.push flows). This
  /// helps keep the router as the single source of truth for navigation and
  /// avoids cases where the user must click a tab twice because of leftover
  /// stacked routes.
  void goToScreensAndClearStack() {
    _config = AppRoutePath.screensList();
    notifyListeners();
    // Clear any non-router pushes that might still be on the native
    // Navigator stack (run after the current frame so the Router has applied
    // its new pages).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        navigatorKey.currentState?.popUntil((route) => route.isFirst);
      } catch (_) {}
    });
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
    auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  Future<void> setNewRoutePath(AppRoutePath configuration) async {
    _config = configuration;
    // Make sure the router rebuilds when the OS/browser requests a path change
    notifyListeners();
  }

  @override
  AppRoutePath get currentConfiguration => _config;

  @override
  Widget build(BuildContext context) {
    // Sync with the browser's current location (helpful for back/forward)
    try {
      final rawLoc = Router.of(context).routeInformationProvider?.value.location;
      if (rawLoc != null) {
        final uri = Uri.parse(rawLoc);
        final path = uri.path.isEmpty ? '/' : uri.path;
        AppRoutePath parsed;
        if (path == '/home') parsed = AppRoutePath.home();
        else if (path == '/' || path == '/login') parsed = AppRoutePath.login();
        else if (path == '/payments') parsed = AppRoutePath.payments();
        else if (path == '/order-history') parsed = AppRoutePath.orderHistory();
        else if (path == '/legal-support') parsed = AppRoutePath.legalSupport();
        else if (path == '/signals') parsed = AppRoutePath.signals();
        else if (path == '/screens') parsed = AppRoutePath.screensList();
        else if (path.startsWith('/screens/')) {
          final slug = path.substring('/screens/'.length);
          parsed = AppRoutePath.savedTable(slug);
        } else {
          parsed = AppRoutePath.home();
        }
        // If browser location indicates a different page, update internal config.
        String canonical(AppRoutePath c) {
          if (c.isLogin) return '/';
          if (c.isPayments) return '/payments';
          if (c.isOrderHistory) return '/order-history';
          if (c.isLegalSupport) return '/legal-support';
          if (c.isSignals) return '/signals';
          if (c.isScreensList) return '/screens';
          if (c.slug != null) return '/screens/${c.slug}';
          return '/home';
        }
        final currentLoc = canonical(_config);
        final parsedLoc = canonical(parsed);
        if (currentLoc != parsedLoc) {
          _config = parsed;
          // Notify so Router rebuilds and the visible page matches the
          // browser location when the user navigates via the address bar
          // or uses back/forward buttons.
          notifyListeners();
        }
      }
    } catch (_) {}
    if (_booting) {
      return Navigator(
        key: navigatorKey,
        pages: const [MaterialPage(child: SplashScreen())],
        onPopPage: (route, result) => route.didPop(result),
      );
    }

    final loggedIn = (auth.idToken ?? '').isNotEmpty;
    final pages = <Page>[];

    // Small helper to produce a stable key for the current route so the
    // Navigator can tell when the intended page changes (important when
    // switching tabs via URL without pushing new routes).
    String canonicalKeyFor(AppRoutePath c) {
      if (c.isLogin) return '/';
      if (c.isPayments) return '/payments';
      if (c.isOrderHistory) return '/order-history';
      if (c.isLegalSupport) return '/legal-support';
      if (c.isSignals) return '/signals';
      if (c.isScreensList) return '/screens';
      if (c.slug != null) return '/screens/${c.slug}';
      return '/home';
    }

    if (_config.isLogin) {
      pages.add(MaterialPage(key: ValueKey(canonicalKeyFor(_config)), child: const GoogleSignInScreen()));
    } else if (_config.isPayments) {
      if (!loggedIn) {
        pages.add(MaterialPage(key: ValueKey('/'), child: const GoogleSignInScreen()));
      } else {
        // Show main page but focus Payments tab so the top nav remains visible.
        pages.add(MaterialPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage(initialIndex: 3)));
      }
    } else if (_config.isOrderHistory) {
      if (!loggedIn) {
        pages.add(MaterialPage(key: ValueKey('/'), child: const GoogleSignInScreen()));
      } else {
        pages.add(MaterialPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage(initialIndex: 4)));
      }
    } else if (_config.isLegalSupport) {
      if (!loggedIn) {
        pages.add(MaterialPage(key: ValueKey('/'), child: const GoogleSignInScreen()));
      } else {
        pages.add(MaterialPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage(initialIndex: 5)));
      }
    } else if (_config.isScreensList) {
      // Show the main page but focus the Saved / Screens tab when the route is `/screens`.
      if (!loggedIn) {
        pages.add(MaterialPage(key: ValueKey('/'), child: const GoogleSignInScreen()));
      } else {
        pages.add(MaterialPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage(initialIndex: 1)));
      }
    } else if (_config.isSignals) {
      if (!loggedIn) {
        pages.add(MaterialPage(key: ValueKey('/'), child: const GoogleSignInScreen()));
      } else {
        // Show main page but focus Signals tab so the top nav remains visible.
        pages.add(MaterialPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage(initialIndex: 2)));
      }
    } else if (_config.slug != null && _config.slug!.isNotEmpty) {
      pages.add(MaterialPage(key: ValueKey('/screens/${_config.slug}'), child: SavedTableDetailScreen(slug: _config.slug!)));
    } else if (_config.isHome && loggedIn) {
      pages.add(MaterialPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage()));
    } else {
      pages.add(MaterialPage(key: ValueKey('/'), child: const GoogleSignInScreen()));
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

  void goOrderHistory() {
    _config = AppRoutePath.orderHistory();
    notifyListeners();
  }

  void goLegalSupport() {
    _config = AppRoutePath.legalSupport();
    notifyListeners();
  }

  // no per-signal navigation helper (signals is list-only)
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
  // Use path-based URLs (e.g. /screens) instead of hash-based URLs (#/screens).
  // Note: when deploying to a web server you must configure it to serve
  // index.html for all app routes so deep links work (typical rewrite rule).
  setUrlStrategy(PathUrlStrategy());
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
