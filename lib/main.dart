import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
// Use a tiny JS interop call to invoke the global `hideSplash` defined in
// `web/index.html` so we can remove the separate splash handoff files.
// `dart:js` is only used at runtime on the web; guard calls with `kIsWeb`.
import 'dart:js' as _js;
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:provider/provider.dart';
import 'package:seo/seo.dart';
import 'SEO/seo_util.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'constants/app_theme.dart';
import 'config.dart';
import 'provider/auth_provider.dart';
import 'utils/http_helper.dart';
import 'screens/main_page.dart';
import 'screens/SignIn/google_signin_screen.dart';
import 'screens/SavedTable/saved_table_detail_screen.dart';
// Removed: payments discontinued (Razorpay gone)
// import 'screens/order_history_screen.dart';
import 'screens/legal_support_screen.dart';
import 'screens/company/company_detail_screen.dart';
// Removed: News tab discontinued
// import 'screens/News/news_detail.dart';
import 'screens/about_screen.dart';
import 'screens/learn_screen.dart';
// payments and signals are now shown inside MainPage so the direct imports
// here are no longer needed.

/// ---------- ROUTE MODEL ----------
class AppRoutePath {
  final String? slug;
  // final String? newsSlug;
  final String? companyTicker;
  final String? learnTopic;
  final bool isLogin;
  final bool isHome;
  // final bool isPayments;
  // final bool isSignals;
  // final bool isOrderHistory;
  final bool isLegalSupport;
  final bool isScreensList;
  final bool isCompany;
  final bool isBacktesting;
  // final bool isNews;
  final bool isAbout;
  final bool isLearn;
  // no per-signal id routing; signals is a list page only

  const AppRoutePath._({
    this.slug,
    // this.newsSlug,
    this.companyTicker,
    this.learnTopic,
    required this.isLogin,
    required this.isHome,
    // required this.isPayments,
    // required this.isSignals,
    // required this.isOrderHistory,
    required this.isLegalSupport,
    required this.isScreensList,
    required this.isCompany,
    required this.isBacktesting,
    // required this.isNews,
    required this.isAbout,
    required this.isLearn,
  });

  AppRoutePath.home()
      : this._(
          isLogin: false,
          isHome: true,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          isLegalSupport: false,
          isScreensList: false,
          isCompany: false,
          isBacktesting: false,
          // isNews: false,
          isAbout: false,
          isLearn: false,
        );

  AppRoutePath.screensList()
      : this._(
          isLogin: false,
          isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          isLegalSupport: false,
          isScreensList: true,
          isCompany: false,
          isBacktesting: false,
          // isNews: false,
          isAbout: false,
          isLearn: false,
        );

  AppRoutePath.login()
      : this._(
          isLogin: true,
          isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          isLegalSupport: false,
          isScreensList: false,
          isCompany: false,
          isBacktesting: false,
          // isNews: false,
          isAbout: false,
          isLearn: false,
        );

  AppRoutePath.savedTable(String slug)
      : this._(
          slug: slug,
          isLogin: false,
          isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          isLegalSupport: false,
          isScreensList: false,
          isCompany: false,
          isBacktesting: false,
          // isNews: false,
          isAbout: false,
          isLearn: false,
        );

  // Removed: payments discontinued (Razorpay gone)
  // AppRoutePath.payments()
      // : this._(
          // isLogin: false,
          // isHome: false,
          // isPayments: true,
          // isSignals: false,
          // isOrderHistory: false,
          // isLegalSupport: false,
          // isScreensList: false,
          // isCompany: false,
          // isBacktesting: false,
          // isNews: false,
          // isAbout: false,
          // isLearn: false,
        // );

  // Removed: Signals discontinued (trade-idea service storage gone)
  // AppRoutePath.signals()
      // : this._(
          // isLogin: false,
          // isHome: false,
          // // isPayments: false,
          // isSignals: true,
          // // isOrderHistory: false,
          // isLegalSupport: false,
          // isScreensList: false,
          // isCompany: false,
          // isBacktesting: false,
          // // isNews: false,
          // isAbout: false,
          // isLearn: false,
        // );

  // Removed: payments discontinued (Razorpay gone)
  // AppRoutePath.orderHistory()
      // : this._(
          // isLogin: false,
          // isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: true,
          // isLegalSupport: false,
          // isScreensList: false,
          // isCompany: false,
          // isBacktesting: false,
          // isNews: false,
          // isAbout: false,
          // isLearn: false,
        // );

  AppRoutePath.legalSupport()
      : this._(
          isLogin: false,
          isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          isLegalSupport: true,
          isScreensList: false,
          isCompany: false,
          isBacktesting: false,
          // isNews: false,
          isAbout: false,
          isLearn: false,
        );

  AppRoutePath.company(String ticker)
      : this._(
          companyTicker: ticker,
          isLogin: false,
          isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          isLegalSupport: false,
          isScreensList: false,
          isCompany: true,
          isBacktesting: false,
          // isNews: false,
          isAbout: false,
          isLearn: false,
        );

  AppRoutePath.backtesting()
      : this._(
          isLogin: false,
          isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          isLegalSupport: false,
          isScreensList: false,
          isCompany: false,
          isBacktesting: true,
          // isNews: false,
          isAbout: false,
          isLearn: false,
        );

  // Removed: News tab discontinued
  // AppRoutePath.news()
      // : this._(
          // isLogin: false,
          // isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          // isLegalSupport: false,
          // isScreensList: false,
          // isCompany: false,
          // isBacktesting: false,
          // isNews: true,
          // isAbout: false,
          // isLearn: false,
        // );

  // Removed: News tab discontinued
  // AppRoutePath.newsDetail(String slug)
      // : this._(
          // newsSlug: slug,
          // isLogin: false,
          // isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          // isLegalSupport: false,
          // isScreensList: false,
          // isCompany: false,
          // isBacktesting: false,
          // isNews: true,
          // isAbout: false,
          // isLearn: false,
        // );

  AppRoutePath.about()
      : this._(
          isLogin: false,
          isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          isLegalSupport: false,
          isScreensList: false,
          isCompany: false,
          isBacktesting: false,
          // isNews: false,
          isAbout: true,
          isLearn: false,
        );

  AppRoutePath.learn([String? topic])
      : this._(
          learnTopic: topic,
          isLogin: false,
          isHome: false,
          // isPayments: false,
          // isSignals: false,
          // isOrderHistory: false,
          isLegalSupport: false,
          isScreensList: false,
          isCompany: false,
          isBacktesting: false,
          // isNews: false,
          isAbout: false,
          isLearn: true,
        );
}

class AppRouteInformationParser extends RouteInformationParser<AppRoutePath> {
    @override
    Future<AppRoutePath> parseRouteInformation(
      RouteInformation routeInformation) async {
    // `routeInformation.location` can be null on some platforms; default to '/'.
    final rawLoc = routeInformation.location;
    // routeInformation.location can be either a path ('/screens') or an
    // absolute URL ('http://localhost:9000/screens/...') depending on the
    // platform and provider. Parse as a URI and use its path component so
    // route matching works reliably.
    final uri = Uri.parse(rawLoc);
    final path = uri.path.isEmpty ? '/' : uri.path;

  // Treat '/' and '/home' as the public home page. '/login' is the explicit login route.
  if (path == '/' || path == '/home') return AppRoutePath.home();
  if (path == '/login') return AppRoutePath.login();
    if (path == '/about') return AppRoutePath.about();
    if (path == '/learn') return AppRoutePath.learn();
    // Removed: News tab discontinued
    // if (path == '/news') return AppRoutePath.news();
    // Removed: payments discontinued (Razorpay gone)
    // if (path == '/payments') return AppRoutePath.payments();
    // if (path == '/order-history') return AppRoutePath.orderHistory();
    if (path == '/legal-support') return AppRoutePath.legalSupport();
    // Removed: Signals discontinued (trade-idea service storage gone)
    // if (path == '/signals') return AppRoutePath.signals();
    if (path == '/screens') return AppRoutePath.screensList();
    if (path == '/login') return AppRoutePath.login();
    if (path.startsWith('/company/')) {
      final ticker = path.substring('/company/'.length);
      return AppRoutePath.company(ticker);
    }
    // Removed: News tab discontinued
    // if (path.startsWith('/news/')) {
      // final slug = path.substring('/news/'.length);
      // return AppRoutePath.newsDetail(slug);
    // }
    if (path.startsWith('/learn/')) {
      final topic = path.substring('/learn/'.length);
      return AppRoutePath.learn(topic);
    }
    if (path.startsWith('/screens/')) {
      final slug = path.substring('/screens/'.length);
      return AppRoutePath.savedTable(slug);
    }
    return AppRoutePath.home();
  }

  @override
  RouteInformation restoreRouteInformation(AppRoutePath configuration) {
  // When the app is on the login route, use '/login'
  if (configuration.isLogin) return const RouteInformation(location: '/login');
    // Removed: payments discontinued (Razorpay gone)
    // if (configuration.isPayments) return const RouteInformation(location: '/payments');
  // if (configuration.isOrderHistory) return const RouteInformation(location: '/order-history');
  if (configuration.isLegalSupport) return const RouteInformation(location: '/legal-support');
  if (configuration.isAbout) return const RouteInformation(location: '/about');
  if (configuration.isLearn) {
      if ((configuration.learnTopic ?? '').isNotEmpty) {
        return RouteInformation(location: '/learn/${configuration.learnTopic}');
      }
      return const RouteInformation(location: '/learn');
    }
  // Removed: News tab discontinued
  // if (configuration.newsSlug != null) {
      // return RouteInformation(location: '/news/${configuration.newsSlug}');
    // }
  // if (configuration.isNews) return const RouteInformation(location: '/news');
  // Removed: Signals discontinued (trade-idea service storage gone)
  // if (configuration.isSignals) return const RouteInformation(location: '/signals');
  if (configuration.isScreensList) return const RouteInformation(location: '/screens');
    if (configuration.isCompany && configuration.companyTicker != null) return RouteInformation(location: '/company/${configuration.companyTicker}');
    // Removed: News tab discontinued
    // if (configuration.newsSlug != null) {
      // return RouteInformation(location: '/news/${configuration.newsSlug}');
    // }
    if (configuration.slug != null) {
      return RouteInformation(location: '/screens/${configuration.slug}');
    }
    return const RouteInformation(location: '/');
  }
}

/// Page subclass that disables transitions by returning a zero-duration route.
class NoTransitionPage<T> extends Page<T> {
  final Widget child;
  NoTransitionPage({required LocalKey key, required this.child}) : super(key: key);

  @override
  Route<T> createRoute(BuildContext context) {
    return PageRouteBuilder<T>(
      settings: this,
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }
}

class RootRouterDelegate extends RouterDelegate<AppRoutePath>
  with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoutePath> {
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  final AuthProviderSignIn auth;
  // Do not gate UI behind a router-level splash; HTML splash covers pre-frame.
  // Start the router on the public home route by default.
  AppRoutePath _config = AppRoutePath.home();

  // NEW: remember where to go after login
  String? _returnSlug;

  RootRouterDelegate(this.auth) {
    // Listen to auth changes and update route accordingly so the browser URL
    // stays in sync when the user signs in or out.
    auth.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    final loggedIn = (auth.idToken ?? '').isNotEmpty;
    // If the user signed out, stay on the current public route unless it's a
    // protected page. Keep Payments and Signals visible with frosted popups;
    // protect only Order History and Legal & Support.
    if (!loggedIn) {
      // final isProtected = _config.isOrderHistory || _config.isLegalSupport; // order history removed
      final isProtected = _config.isLegalSupport;
      if (isProtected) {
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
  // No router-level finishBoot; we render immediately.

  @override
  void dispose() {
    auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  Future<void> setNewRoutePath(AppRoutePath configuration) async {
    _config = configuration;
    // Update SEO metadata for the new route (best-effort; no-op on non-web)
    try {
      updateSeoForRoute(configuration);
    } catch (_) {}
    // Make sure the router rebuilds when the OS/browser requests a path change
    notifyListeners();
  }

  @override
  AppRoutePath get currentConfiguration => _config;

  @override
  Widget build(BuildContext context) {
    // Render pages right away; HTML splash covers pre-first-frame only.

    final loggedIn = (auth.idToken ?? '').isNotEmpty;
    final pages = <Page>[];

    // Small helper to produce a stable key for the current route so the
    // Navigator can tell when the intended page changes (important when
    // switching tabs via URL without pushing new routes).
    String canonicalKeyFor(AppRoutePath c) {
      if (c.isLogin) return '/login';
      // Removed: payments discontinued (Razorpay gone)
      // if (c.isPayments) return '/payments';
      // if (c.isOrderHistory) return '/order-history';
      if (c.isLegalSupport) return '/legal-support';
      if (c.isAbout) return '/about';
      if (c.isLearn) {
        if ((c.learnTopic ?? '').isNotEmpty) return '/learn/${c.learnTopic}';
        return '/learn';
      }
      // Removed: Signals discontinued (trade-idea service storage gone)
      // if (c.isSignals) return '/signals';
      // Removed: News tab discontinued
      // if (c.newsSlug != null) return '/news/${c.newsSlug}';
      // if (c.isNews) return '/news';
      // backtesting removed; use /news instead when needed
      if (c.isScreensList) return '/screens';
      if (c.isCompany && c.companyTicker != null) return '/company/${c.companyTicker}';
      if (c.slug != null) return '/screens/${c.slug}';
      return '/';
    }

    if (_config.isLogin) {
      pages.add(NoTransitionPage(key: ValueKey(canonicalKeyFor(_config)), child: const GoogleSignInScreen()));
    // Removed: payments discontinued (Razorpay gone)
    // } else if (_config.isPayments) {
      // // Always show Payments tab; the screen itself handles login gating
      // // with a frosted overlay if needed.
      // pages.add(NoTransitionPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage(initialIndex: 4)));
    // } else if (_config.isOrderHistory) {
      // if (!loggedIn) {
        // pages.add(NoTransitionPage(key: ValueKey('/login'), child: const GoogleSignInScreen()));
      // } else {
        // // Standalone page (no top nav tabs)
        // pages.add(NoTransitionPage(key: ValueKey(canonicalKeyFor(_config)), child: const OrderHistoryScreen()));
      // }
    } else if (_config.isLegalSupport) {
      if (!loggedIn) {
        pages.add(NoTransitionPage(key: ValueKey('/login'), child: const GoogleSignInScreen()));
      } else {
        // Standalone page (no top nav tabs)
        pages.add(NoTransitionPage(key: ValueKey(canonicalKeyFor(_config)), child: const LegalSupportScreen()));
      }
    } else if (_config.isAbout) {
      pages.add(NoTransitionPage(key: ValueKey(canonicalKeyFor(_config)), child: const AboutScreen()));
    } else if (_config.isLearn) {
      pages.add(NoTransitionPage(key: ValueKey(canonicalKeyFor(_config)), child: LearnScreen(topic: _config.learnTopic)));
    } else if (_config.isScreensList) {
      // Show the main page focused on Saved / Screens; allow anonymous access.
      pages.add(NoTransitionPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage(initialIndex: 1)));
    // Removed: News tab discontinued
    // } else if (_config.newsSlug != null && _config.newsSlug!.isNotEmpty) {
      // pages.add(NoTransitionPage(key: ValueKey('/news/${_config.newsSlug}'), child: NewsDetailScreen(slug: _config.newsSlug!)));
    // } else if (_config.isNews) {
      // pages.add(NoTransitionPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage(initialIndex: 3)));
    // Removed: Signals discontinued (trade-idea service storage gone)
    // } else if (_config.isSignals) {
      // // Always show Signals tab; the screen itself shows frosted login overlay
      // // when the user is not authenticated.
      // pages.add(NoTransitionPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage(initialIndex: 2)));
    } else if (_config.slug != null && _config.slug!.isNotEmpty) {
      pages.add(NoTransitionPage(key: ValueKey('/screens/${_config.slug}'), child: SavedTableDetailScreen(slug: _config.slug!)));
    } else if (_config.isCompany && _config.companyTicker != null) {
      pages.add(NoTransitionPage(key: ValueKey('/company/${_config.companyTicker}'), child: CompanyDetailScreen(ticker: _config.companyTicker!)));
    } else if (_config.isHome) {
      // Home is public; Chat remains gated at the widget level.
      pages.add(NoTransitionPage(key: ValueKey(canonicalKeyFor(_config)), child: const MainPage()));
    } else {
      // Fallback to home for any unknown state
      pages.add(NoTransitionPage(key: const ValueKey('/'), child: const MainPage()));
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
  // Removed: payments discontinued (Razorpay gone)
  // void goPayments() {
    // _config = AppRoutePath.payments();
    // notifyListeners();
  // }
  // Removed: Signals discontinued (trade-idea service storage gone)
  // void goSignals() {
    // _config = AppRoutePath.signals();
    // notifyListeners();
  // }

  // Removed: payments discontinued (Razorpay gone)
  // void goOrderHistory() {
    // _config = AppRoutePath.orderHistory();
    // notifyListeners();
  // }

  void goLegalSupport() {
    _config = AppRoutePath.legalSupport();
    notifyListeners();
  }

  void goBacktesting() {
    // removed - use goNews() instead
  }

  // Removed: News tab discontinued
  // void goNews() {
    // _config = AppRoutePath.news();
    // notifyListeners();
  // }

  // void goToNews(String slug) {
    // _config = AppRoutePath.newsDetail(slug);
    // notifyListeners();
  // }

  void goAbout() {
    _config = AppRoutePath.about();
    notifyListeners();
  }

  void goLearn([String? topic]) {
    _config = AppRoutePath.learn(topic);
    notifyListeners();
  }

  // no per-signal navigation helper (signals is list-only)
}


// No in-app splash; the HTML splash in index.html covers initial blank.

/// ---------- ENTRY ----------
// Small helper to filter noisy web inspector errors that stem from JS interop
// objects being inspected as DiagnosticsNode. We only swallow these specific
// messages and let all other framework errors pass through normally.
bool _isNoisyLegacyJsDiagnostics(String s) {
  final t = s.toLowerCase();
  return t.contains('legacyjavascriptobject') ||
      t.contains('diagnosticsnode') ||
      t.contains('widget_inspector.dart') ||
      t.contains('debugtransformdebugcreator');
}

void main() {
  // Use path-based URLs (e.g. /screens) instead of hash-based URLs (#/screens).
  // Note: when deploying to a web server you must configure it to serve
  // index.html for all app routes so deep links work (typical rewrite rule).
  setUrlStrategy(PathUrlStrategy());
  WidgetsFlutterBinding.ensureInitialized();

  // Filter repeated noisy console spam on web while preserving real errors.
  final originalOnError = FlutterError.onError;
  final originalPresentError = FlutterError.presentError;
  FlutterError.onError = (FlutterErrorDetails details) {
    final s = details.exceptionAsString();
    if (_isNoisyLegacyJsDiagnostics(s)) {
      // Swallow only this known noisy pattern
      return;
    }
    if (originalOnError != null) {
      originalOnError(details);
    } else {
      FlutterError.presentError(details);
    }
  };

  // Some errors are printed via presentError directly; intercept and filter.
  FlutterError.presentError = (FlutterErrorDetails details) {
    try {
      final s = details.exceptionAsString();
      if (_isNoisyLegacyJsDiagnostics(s)) return; // mute spam
    } catch (_) {}
    // originalPresentError is non-null in current SDKs
    originalPresentError(details);
  };

  // Also guard engine-dispatched errors (including async/zone ones).
  WidgetsBinding.instance.platformDispatcher.onError = (Object error, StackTrace stack) {
    final s = error.toString();
    if (_isNoisyLegacyJsDiagnostics(s)) {
      return true; // handled (mute)
    }
    return false; // not handled -> let framework print as usual
  };

  runZonedGuarded(() {
    runApp(const AppRoot());
  }, (error, stack) {
    final s = error.toString();
    if (_isNoisyLegacyJsDiagnostics(s)) {
      // swallow only the inspector spam
      return;
    }
    // Fallback minimal logging for unexpected errors
    debugPrint('Unhandled error: $error\n$stack');
  });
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
  // Whether initial bootstrap (Firebase init + token refresh) has completed.
  final ValueNotifier<bool> _bootstrapped = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _auth = AuthProviderSignIn();
    _parser = AppRouteInformationParser();
    _delegate = RootRouterDelegate(_auth);
    _bootstrap(); // async
  }

  Future<void> _bootstrap() async {
    // 0) Wake the (possibly sleeping) backend in the background.
    unawaited(wakeServer());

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

    // 2) Refresh token & sync backend (best-effort). Not awaited: on a cold
    // start the backend can take up to a minute, and the splash shouldn't
    // wait for it. The auth provider notifies listeners when it lands.
    unawaited(_syncBackendLogin());

    // Bootstrap complete — signal. The static HTML splash is handled by
    // `web/index.html` (it provides `window.hideSplash` and a 30s fallback).
    // Invoke the global `hideSplash()` directly on web to remove the splash
    // immediately without extra files.
    _bootstrapped.value = true;
    if (kIsWeb) {
      try {
        _js.context.callMethod('hideSplash');
      } catch (_) {}
    }
  }

  Future<void> _syncBackendLogin() async {
    try {
      final freshToken = await _auth.getFreshIdToken();
      if ((freshToken ?? '').isNotEmpty) {
        final resp = await http.post(
          Uri.parse("$baseUrl/api/v1/auth/login"),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $freshToken",
          },
        ).timeout(
          // const Duration(seconds: 5),
          kApiTimeout,
          onTimeout: () => throw TimeoutException('Backend login timed out'),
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
      // ignore bootstrap errors (including timeouts)
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthProviderSignIn>.value(
      value: _auth,
      child: SeoController(
        enabled: true,
        tree: WidgetTree(context: context),
        child: MaterialApp.router(
        title: 'Notabear',
        theme: createAppTheme(),
        debugShowCheckedModeBanner: false,
        routeInformationParser: _parser,
        routerDelegate: _delegate,
        builder: (context, child) => Stack(
          children: [
            child ?? const SizedBox.shrink(),
            const _ServerWakingBanner(),
          ],
        ),
        // No in-Flutter overlay: index.html splash is used and Flutter will
        // call hideSplash() when bootstrap completes.
        ),
      ),
    );
  }
}

/// Shown while the free-tier backend wakes from sleep, so slow first
/// requests read as "loading" rather than broken.
class _ServerWakingBanner extends StatelessWidget {
  const _ServerWakingBanner();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: serverWaking,
      builder: (context, waking, _) {
        if (!waking) return const SizedBox.shrink();
        return Positioned(
          left: 0,
          right: 0,
          bottom: 16,
          child: SafeArea(
            child: Center(
              child: Material(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(24),
                elevation: 6,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 12),
                      Text('Waking up server… this can take up to a minute',
                          style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
