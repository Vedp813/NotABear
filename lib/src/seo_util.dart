import 'dart:html' as html;
import '../main.dart';

/// Update or create a `<meta name="...">` tag.
void _setMetaName(String name, String content) {
  try {
    final existing = html.document.head?.querySelector('meta[name="$name"]') as html.MetaElement?;
    if (existing != null) {
      existing.content = content;
      return;
    }
    final meta = html.MetaElement()..name = name..content = content;
    html.document.head?.append(meta);
  } catch (_) {}
}

/// Update or create a `<meta property="og:...">` tag.
void _setMetaProperty(String property, String content) {
  try {
    final existing = html.document.head?.querySelector('meta[property="$property"]') as html.MetaElement?;
    if (existing != null) {
      existing.setAttribute('content', content);
      return;
    }
    final meta = html.MetaElement()..setAttribute('property', property)..content = content;
    html.document.head?.append(meta);
  } catch (_) {}
}

/// Update or create the canonical link element.
void _setCanonical(String url) {
  try {
    final existing = html.document.head?.querySelector('link[rel="canonical"]') as html.LinkElement?;
    if (existing != null) {
      existing.href = url;
      return;
    }
    final link = html.LinkElement()..rel = 'canonical'..href = url;
    html.document.head?.append(link);
  } catch (_) {}
}

/// Public helper: update SEO-relevant tags for a route.
void updateSeoForRoute(AppRoutePath route) {
  // Compute a simple title/description/url for common routes.
  final origin = html.window.location.origin;
  String title = 'Notabear';
  String description = 'Notabear: Your wealth-hunting bear.';
  String url = origin + '/';
  String image = 'https://www.notabear.com/Logo.png';

  if (route.isHome) {
    title = 'Notabear — Home';
    description = 'Discover stock screens, signals, and tools to grow your wealth.';
    url = origin + '/';
  } else if (route.isScreensList) {
    title = 'Screens — Notabear';
    description = 'Browse curated stock screens and trading strategies.';
    url = origin + '/screens';
  } else if (route.isCompany && route.companyTicker != null) {
    title = '${route.companyTicker} — Notabear';
    description = 'View ${route.companyTicker} company details, signals, and screen results.';
    url = origin + '/company/${route.companyTicker}';
  } else if (route.slug != null) {
    title = '${route.slug} — Notabear Screens';
    description = 'Screen results for ${route.slug}.';
    url = origin + '/screens/${route.slug}';
  } else if (route.isSignals) {
    title = 'Signals — Notabear';
    description = 'Realtime trading signals and market insights.';
    url = origin + '/signals';
  } else if (route.isLogin) {
    title = 'Sign In — Notabear';
    description = 'Sign in to access saved screens and premium features.';
    url = origin + '/login';
  } else if (route.isOrderHistory) {
    title = 'Order History — Notabear';
    description = 'Your past orders and transactions.';
    url = origin + '/order-history';
  } else if (route.isLegalSupport) {
    title = 'Legal & Support — Notabear';
    description = 'Help center, terms, and support contact.';
    url = origin + '/legal-support';
  }

  // Apply.
  try {
    html.document.title = title;
  } catch (_) {}
  _setMetaName('description', description);
  _setMetaName('twitter:card', 'summary_large_image');
  _setMetaName('twitter:image', image);
  _setMetaName('twitter:image:alt', 'Notabear logo');
  _setMetaProperty('og:title', title);
  _setMetaProperty('og:description', description);
  _setMetaProperty('og:image', image);
  _setMetaProperty('og:url', url);
  _setCanonical(url);
}

/// Set explicit metadata values (useful for dynamic content like company pages)
void setCustomMeta({String? title, String? description, String? image, String? url}) {
  try {
    if (title != null) html.document.title = title;
  } catch (_) {}
  if (description != null) _setMetaName('description', description);
  if (image != null) {
    _setMetaName('twitter:image', image);
    _setMetaProperty('og:image', image);
  }
  if (url != null) {
    _setMetaProperty('og:url', url);
    _setCanonical(url);
  }
}
