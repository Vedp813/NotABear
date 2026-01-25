import 'dart:html' as html;
import 'dart:convert';
import '../main.dart';
import 'SavedScreens/popular_screens.dart';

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
  // Use the full URL so we can include query/page info when needed.
  final locationPath = html.window.location.pathname ?? '';
  final locationSearch = html.window.location.search ?? '';
  String pageSuffix = '';
  try {
    // Append page number when present (e.g. ?page=2)
    final params = Uri.splitQueryString(locationSearch.replaceFirst('?', ''));
    if (params.containsKey('page')) {
      final p = int.tryParse(params['page'] ?? '0') ?? 0;
      if (p > 1) pageSuffix = ' — Page $p';
    }
  } catch (_) {}
  String title = 'Notabear';
  // SEO-focused description — include "screener" and related keywords.
  String description = 'Notabear — powerful stock screener and market insights. Find trading screens, realtime signals, and tools to discover high-potential stocks.';
  String url = origin + '/';
  String image = 'https://www.notabear.com/Logo.png';

  if (route.isHome) {
    title = 'Notabear';
    description = 'Notabear stock screener: powerful, fast, and intelligent. Scan markets with advanced filters, save screens, and get realtime signals to discover trading opportunities.';
    url = origin + '/';
  } else if (route.isScreensList) {
    // Include a short query snippet when available so multiple query pages
    // do not share identical titles.
    String qsnippet = '';
    try {
      final params = Uri.splitQueryString(locationSearch.replaceFirst('?', ''));
      final q = params['q'] ?? params['query'] ?? '';
      if (q != null && q.isNotEmpty) {
        // keep first 60 chars and clean whitespace
        qsnippet = ' — ${q.replaceAll(RegExp(r"\s+"), ' ').trim().substring(0, q.length.clamp(0, 60))}';
      }
    } catch (_) {}
    title = 'Stock Screener$qsnippet — Notabear$pageSuffix';
    description = 'Browse curated stock screens and trading strategies. Use our screener filters to find stocks by technicals, fundamentals, volume, and more.';
    url = origin + '/screens' + locationSearch;
  } else if (route.isCompany && route.companyTicker != null) {
    title = '${route.companyTicker} — Company Details & Screener Results — Notabear';
    description = '${route.companyTicker} company details, signals, and screener results. View fundamentals, charts, and related screens.';
    url = origin + '/company/${route.companyTicker}';
  } else if (route.slug != null) {
    // Make slug human-friendly for the title (replace dashes, underscores)
    String pretty = route.slug ?? '';
    try {
      pretty = Uri.decodeComponent(pretty);
    } catch (_) {}
    pretty = pretty.replaceAll(RegExp(r'[-_]+'), ' ').trim();
    if (pretty.length > 60) pretty = pretty.substring(0, 57) + '...';
    title = '$pretty — Screener Results — Notabear$pageSuffix';
    description = 'Screener results for $pretty — filter, sort, and analyze matched stocks. Export or save this screen for later.';
    url = origin + '/screens/${route.slug}' + locationSearch;
    // If this slug is one of our popular screens, boost SEO metadata
    // using the curated title/description/keywords.
    try {
      final p = popularScreens[route.slug];
      if (p != null) {
        // Override description/title hints for OG/meta/JSON-LD
        description = p['description'] ?? description;
        final pTitle = p['title'] ?? title;
        final ks = (p['keywords'] as List<dynamic>?)?.map((e) => e.toString()).join(', ');
        if (ks != null && ks.isNotEmpty) {
          try {
            _setMetaName('keywords', ks);
          } catch (_) {}
        }
        // Use the popular-screen title for OG/twitter but keep visible tab text as 'Notabear'.
        try {
          _setMetaName('twitter:title', pTitle);
          _setMetaProperty('og:title', pTitle);
        } catch (_) {}

        // Mark priority and inject an ItemList JSON-LD to highlight importance
        try {
          final itemList = {
            '@context': 'https://schema.org',
            '@type': 'ItemList',
            'name': pTitle,
            'itemListElement': [
              {
                '@type': 'ListItem',
                'position': 1,
                'url': url,
                'name': pTitle,
                'description': description
              }
            ]
          };
          _setJsonLd(itemList);
          // BreadcrumbList for the screen (Home → Screens → Screen)
          final breadcrumb = {
            '@context': 'https://schema.org',
            '@type': 'BreadcrumbList',
            'itemListElement': [
              {
                '@type': 'ListItem',
                'position': 1,
                'name': 'Home',
                'item': origin + '/'
              },
              {
                '@type': 'ListItem',
                'position': 2,
                'name': 'Screens',
                'item': origin + '/screens'
              },
              {
                '@type': 'ListItem',
                'position': 3,
                'name': pTitle,
                'item': url
              }
            ]
          };
          _setJsonLd(breadcrumb);
        } catch (_) {}
      }
    } catch (_) {}
  } else if (route.isSignals) {
    title = 'Realtime Signals & Market Insights — Notabear';
    description = 'Realtime trading signals, alerts, and market insights. Get notified of actionable setups discovered by our screener and algorithms.';
    url = origin + '/signals';
  } else if (route.isLogin) {
    title = 'Sign In — Notabear';
    description = 'Sign in to access your saved screens, premium screener features, and realtime signals.';
    url = origin + '/login';
  } else if (route.isOrderHistory) {
    title = 'Order History — Notabear';
    description = 'Your order history and transactions.';
    url = origin + '/order-history';
  } else if (route.isLegalSupport) {
    title = 'Legal & Support — Notabear';
    description = 'Help center, terms, and support contact.';
    url = origin + '/legal-support';
  }

  // Apply.
  try {
    // Keep the visible document title simple: 'Notabear'.
    // Use a separate meta/OG title that includes screener keywords for SEO.
    final metaTitle = title.length > 70 ? title.substring(0, 67) + '...' : title;
    html.document.title = 'Notabear';
    _setMetaName('twitter:title', metaTitle);
    _setMetaProperty('og:title', metaTitle);
  } catch (_) {}
  // Add keyword meta (best-effort) including 'screener' related phrases.
  try {
    final keywords = 'stock screener, screener, market screener, trading screener, stock scanner, realtime signals, Notabear';
    _setMetaName('keywords', keywords);
  } catch (_) {}
  _setMetaName('description', description);
  // Truncate description to ~160 chars
  try {
    final safeDesc = description.length > 160 ? description.substring(0, 157) + '...' : description;
    _setMetaName('description', safeDesc);
  } catch (_) {}
  _setMetaName('twitter:card', 'summary_large_image');
  _setMetaName('twitter:image', image);
  _setMetaName('twitter:image:alt', 'Notabear logo');
  _setMetaProperty('og:description', description);
  _setMetaProperty('og:image', image);
  _setMetaProperty('og:url', url);
  _setCanonical(url);
  // Structured data: WebPage JSON-LD to improve clarity for crawlers.
  try {
    final jsonLd = {
      '@context': 'https://schema.org',
      '@type': 'WebPage',
      'name': title,
      'description': description,
      'url': url,
      'publisher': {
        '@type': 'Organization',
        'name': 'Notabear',
        'logo': {'@type': 'ImageObject', 'url': image}
      }
    };
    _setJsonLd(jsonLd);
    // Also expose a WebSite schema with search action to help crawlers
    final websiteLd = {
      '@context': 'https://schema.org',
      '@type': 'WebSite',
      'name': 'Notabear',
      'url': origin + '/',
      'potentialAction': {
        '@type': 'SearchAction',
        'target': origin + '/screens?q={search_term_string}',
        'query-input': 'required name=search_term_string'
      }
    };
    _setJsonLd(websiteLd);
  } catch (_) {}
  // Encourage indexing for canonical pages; if you need to block indexing
  // for certain routes add logic here to set 'noindex'.
  _setMetaName('robots', 'index,follow');
}

/// Inject or update a JSON-LD <script type="application/ld+json"> element.
void _setJsonLd(Map<String, dynamic> data) {
  try {
    final head = html.document.head;
    if (head == null) return;
    // Reuse existing script element if present
    final existing = head?.querySelector('script[type="application/ld+json"][data-generated="notabear"]') as html.ScriptElement?;
    final json = const JsonEncoder.withIndent('  ').convert(data);
    if (existing != null) {
      existing.text = json;
      return;
    }
    final script = html.ScriptElement()
      ..type = 'application/ld+json'
      ..setAttribute('data-generated', 'notabear')
      ..text = json;
    head.append(script);
  } catch (_) {}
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
