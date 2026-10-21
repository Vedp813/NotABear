import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final repoRoot = Directory.current.path;
  final configPath = '$repoRoot/lib/config.dart';
  final webPath = '$repoRoot/web';

  String baseUrl = await _readBaseUrl(configPath);
  if (baseUrl.isEmpty) {
    stderr.writeln('Could not determine baseUrl from lib/config.dart. Pass BASE_URL env var instead.');
    baseUrl = Platform.environment['BASE_URL'] ?? '';
    if (baseUrl.isEmpty) exit(1);
  }

  stdout.writeln('Using baseUrl: $baseUrl');

  final screens = await _fetchThemeScreens(baseUrl);
  // Merge in hard-coded popular screens so they are guaranteed to be crawled
  final popular = await _readPopularSlugs('$repoRoot/lib/SEO/SavedScreens/popular_screens.dart');
  for (final s in popular) {
    if (!screens.any((e) => (e['slug'] ?? '').toString() == s)) {
      screens.insert(0, {'slug': s});
    }
  }
  if (screens.isEmpty) {
    stdout.writeln('No screens returned from API.');
    exit(0);
  }

  // ensure web dir exists
  final webDir = Directory(webPath);
  if (!webDir.existsSync()) webDir.createSync(recursive: true);

  // chunk size: 1000 per sitemap
  const chunkSize = 1000;
  final chunks = <List<Map<String, dynamic>>>[];
  for (var i = 0; i < screens.length; i += chunkSize) {
    chunks.add(screens.sublist(i, (i + chunkSize).clamp(0, screens.length)));
  }

  final generated = <String>[];
  for (var i = 0; i < chunks.length; i++) {
    final fileName = i == 0 ? 'sitemap-screens.xml' : 'sitemap-screens.xml?p=${i + 1}';
    final file = File('${webDir.path}/sitemap-screens${i == 0 ? '' : '-p${i + 1}'}.xml');
    final content = _buildUrlset(chunks[i]);
    file.writeAsStringSync(content);
    generated.add(fileName);
    stdout.writeln('Wrote ${file.path} (${chunks[i].length} items)');
  }

  // Discover public user-created screens and publish a dedicated sitemap.
  try {
    final userScreens = await _fetchPublicUserScreens(baseUrl);
    if (userScreens.isNotEmpty) {
      final userChunks = <List<Map<String, dynamic>>>[];
      for (var i = 0; i < userScreens.length; i += chunkSize) {
        userChunks.add(userScreens.sublist(i, (i + chunkSize).clamp(0, userScreens.length)));
      }
      for (var i = 0; i < userChunks.length; i++) {
        final fileName = i == 0 ? 'sitemap-screens-users.xml' : 'sitemap-screens-users.xml?p=${i + 1}';
        final file = File('${webDir.path}/sitemap-screens-users${i == 0 ? '' : '-p${i + 1}'}.xml');
        final content = _buildUrlset(userChunks[i]);
        file.writeAsStringSync(content);
        generated.add(fileName);
        stdout.writeln('Wrote ${file.path} (${userChunks[i].length} user screens)');
      }
    }
  } catch (e) {
    stderr.writeln('Failed to write user screens sitemap: $e');
  }

  // Removed: News discontinued (GET /news no longer exists)
  // // Fetch news list and write news sitemaps
  // final news = await _fetchNewsList(baseUrl);
  // if (news.isNotEmpty) {
    // final newsChunks = <List<Map<String, dynamic>>>[];
    // for (var i = 0; i < news.length; i += 1000) {
      // newsChunks.add(news.sublist(i, (i + 1000).clamp(0, news.length)));
    // }
    // for (var i = 0; i < newsChunks.length; i++) {
      // final fileName = i == 0 ? 'sitemap-posts.xml' : 'sitemap-posts.xml?p=${i + 1}';
      // final file = File('${webDir.path}/sitemap-posts${i == 0 ? '' : '-p${i + 1}'}.xml');
      // final content = _buildNewsUrlset(newsChunks[i]);
      // file.writeAsStringSync(content);
      // generated.add(fileName);
      // stdout.writeln('Wrote ${file.path} (${newsChunks[i].length} news items)');
    // }
  // }

  // Build company sitemap from discovered stock tickers.
  try {
    final companyTickers = await _fetchCompanyTickers(baseUrl);
    if (companyTickers.isNotEmpty) {
      final companyFile = File('${webDir.path}/sitemap-companies.xml');
      companyFile.writeAsStringSync(_buildCompanyUrlset(companyTickers));
      generated.add('sitemap-companies.xml');
      stdout.writeln('Wrote ${companyFile.path} (${companyTickers.length} companies)');
    }
  } catch (e) {
    stderr.writeln('Failed to write company sitemap: $e');
  }

  // Removed: Signals discontinued (trade-idea service storage gone)
  // // Fetch signals from dedicated service (host/base can be overridden via env)
  // try {
    // final signalsHost = Platform.environment['SIGNALS_HOST'] ?? 'https://tradeideaservice-production.up.railway.app';
    // final signalsBase = Platform.environment['SIGNALS_BASE'] ?? '/api/v1/trade';
    // final signals = await _fetchSignalsList(signalsHost, signalsBase);
    // if (signals.isNotEmpty) {
      // final sigChunks = <List<Map<String, dynamic>>>[];
      // for (var i = 0; i < signals.length; i += chunkSize) {
        // sigChunks.add(signals.sublist(i, (i + chunkSize).clamp(0, signals.length)));
      // }
      // for (var i = 0; i < sigChunks.length; i++) {
        // final fileName = i == 0 ? 'sitemap-signals.xml' : 'sitemap-signals.xml?p=${i + 1}';
        // final file = File('${webDir.path}/sitemap-signals${i == 0 ? '' : '-p${i + 1}'}.xml');
        // final content = _buildSignalsUrlsetFromItems(sigChunks[i]);
        // file.writeAsStringSync(content);
        // generated.add(fileName);
        // stdout.writeln('Wrote ${file.path} (${sigChunks[i].length} signals)');
      // }

      // await _prerenderSignalPages(signals, webDir.path);
      // stdout.writeln('Prerendered signal sub-pages into web/signals/');
    // } else {
      // // fallback: include the signals list page so crawlers find it
      // final signalsFileName = 'sitemap-signals.xml';
      // final signalsFile = File('${webDir.path}/$signalsFileName');
      // signalsFile.writeAsStringSync(_buildSignalsIndex());
      // generated.add(signalsFileName);
      // stdout.writeln('Wrote ${signalsFile.path} (signals index fallback)');
    // }
  // } catch (e) {
    // stderr.writeln('Failed to write signals sitemap: $e');
  // }

  // Add static homepage sitemap
  final staticFile = File('${webDir.path}/sitemap-static.xml');
  staticFile.writeAsStringSync(_buildStaticSitemap());
  generated.add('sitemap-static.xml');
  stdout.writeln('Wrote ${staticFile.path}');

  // Write main sitemap.xml as sitemapindex referencing all generated (matches screener.in structure)
  final primary = File('${webDir.path}/sitemap.xml');
  primary.writeAsStringSync(_buildSitemapIndex(generated));
  stdout.writeln('Wrote ${primary.path}');

  // Prerender static pages for popular screens to improve SEO (OG/twitter/meta + JSON-LD)
  try {
    await _prerenderPopularScreens(baseUrl, popular, webDir.path);
    stdout.writeln('Prerendered popular screens into web/screens/');
  } catch (e) {
    stderr.writeln('Prerender error: $e');
  }

  stdout.writeln('Done.');
}

Future<String> _readBaseUrl(String configPath) async {
  try {
    final txt = await File(configPath).readAsString();
      final match = RegExp(r"baseUrl\s*=\s*'([^']+?)'").firstMatch(txt);
    if (match != null) return match.group(1) ?? '';
    // try double quotes
    final match2 = RegExp(r'baseUrl\s*=\s*\"([^\"]+?)\"').firstMatch(txt);
    if (match2 != null) return match2.group(1) ?? '';
  } catch (_) {}
  return '';
}

Future<List<Map<String, dynamic>>> _fetchThemeScreens(String baseUrl) async {
  try {
    final uri = Uri.parse('$baseUrl/api/v1/screen/get-all-theme-based-screens');
    final client = HttpClient();
    final req = await client.postUrl(uri);
    req.headers.set('content-type', 'application/json');
    req.add(utf8.encode(jsonEncode({'page': 1, 'limit': 10000})));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode == 200) {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded.containsKey('data')) {
        final list = decoded['data'] as List<dynamic>;
        return List<Map<String, dynamic>>.from(list.map((e) => Map<String, dynamic>.from(e as Map)));
      }
      if (decoded is List) {
        return List<Map<String, dynamic>>.from(decoded.map((e) => Map<String, dynamic>.from(e as Map)));
      }
    }
    stderr.writeln('Fetch failed: ${res.statusCode}');
  } catch (e) {
    stderr.writeln('Fetch error: $e');
  }
  return [];
}

Future<List<Map<String, dynamic>>> _fetchPublicUserScreens(String baseUrl) async {
  // Query public search using broad seeds to discover user-published screens.
  const seeds = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final out = <Map<String, dynamic>>[];
  final seen = <String>{};

  try {
    final client = HttpClient();
    for (final ch in seeds.split('')) {
      final uri = Uri.parse('$baseUrl/api/v1/screen/search?title=$ch');
      final req = await client.getUrl(uri);
      final res = await req.close();
      if (res.statusCode != 200) continue;
      final body = await res.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map || decoded['data'] is! List) continue;

      final list = List<dynamic>.from(decoded['data'] as List<dynamic>);
      for (final item in list) {
        if (item is! Map) continue;
        final m = Map<String, dynamic>.from(item);
        final slug = (m['slug'] ?? m['url'] ?? '').toString().trim();
        if (slug.isEmpty) continue;
        final canonical = _normalizeScreenSlug(slug);
        if (canonical.isEmpty || !seen.add(canonical)) continue;
        out.add(m);
      }
    }
    client.close(force: true);
  } catch (e) {
    stderr.writeln('Public screens fetch error: $e');
  }

  return out;
}

Future<List<String>> _fetchCompanyTickers(String baseUrl) async {
  const pageSize = 200;
  const maxPages = 5;
  final out = <String>[];
  final seen = <String>{};

  try {
    final client = HttpClient();
    for (var page = 1; page <= maxPages; page++) {
      final uri = Uri.parse('$baseUrl/api/v1/stocks/screen');
      final req = await client.postUrl(uri);
      req.headers.set('content-type', 'application/json');
      req.add(utf8.encode(jsonEncode({'query': '', 'page': page, 'limit': pageSize})));

      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode != 200) break;

      final decoded = jsonDecode(body);
      if (decoded is! Map || decoded['data'] is! List) break;
      final rows = List<dynamic>.from(decoded['data'] as List<dynamic>);
      if (rows.isEmpty) break;

      for (final row in rows) {
        if (row is! Map) continue;
        final m = Map<String, dynamic>.from(row);
        final candidates = [
          m['ticker'],
          m['symbol'],
          m['nse_code'],
          m['bse_code'],
          m['code'],
          m['stock_code'],
        ];

        for (final c in candidates) {
          final t = (c ?? '').toString().trim().toUpperCase();
          if (t.isEmpty) continue;
          // Prefer symbol-like tickers for /company/<ticker> pages.
          if (!RegExp(r'^[A-Z][A-Z0-9._-]{0,20}$').hasMatch(t)) continue;
          if (seen.add(t)) {
            out.add(t);
          }
          break;
        }
      }

      if (rows.length < pageSize) break;
    }
    client.close(force: true);
  } catch (e) {
    stderr.writeln('Company tickers fetch error: $e');
  }

  return out;
}

String _buildCompanyUrlset(List<String> tickers) {
  final buffer = StringBuffer();
  final now = DateTime.now().toIso8601String().split('T')[0];
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');
  for (final t in tickers) {
    final safe = Uri.encodeComponent(t);
    buffer.writeln('  <url>');
    buffer.writeln('    <loc>https://www.notabear.com/company/$safe</loc>');
    buffer.writeln('    <lastmod>$now</lastmod>');
    buffer.writeln('    <changefreq>weekly</changefreq>');
    buffer.writeln('    <priority>0.6</priority>');
    buffer.writeln('  </url>');
  }
  buffer.writeln('</urlset>');
  return buffer.toString();
}

String _buildUrlset(List<Map<String, dynamic>> items) {
  final buffer = StringBuffer();
  final seenLoc = <String>{};
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">');
  for (final it in items) {
    final rawSlug = (it['slug'] ?? it['url'] ?? '').toString();
    if (rawSlug.isEmpty) continue;
    final slug = _normalizeScreenSlug(rawSlug);
    final loc = _makeAbsolute(slug);
    if (!seenLoc.add(loc)) continue;
    buffer.writeln('  <url>');
    buffer.writeln('    <loc>$loc</loc>');
    final date = (it['updated_at'] ?? it['created_at'] ?? '').toString();
    if (date.isNotEmpty) {
      // try to format to ISO 8601 date only (YYYY-MM-DD format like screener.in)
      try {
        final dt = DateTime.parse(date);
        buffer.writeln('    <lastmod>${dt.toIso8601String().split('T')[0]}</lastmod>');
      } catch (_) {
        // ignore
      }
    }
    buffer.writeln('    <changefreq>daily</changefreq>');
    buffer.writeln('    <priority>0.5</priority>');
    buffer.writeln('  </url>');
  }
  buffer.writeln('</urlset>');
  return buffer.toString();
}

String _normalizeScreenSlug(String slug) {
  final raw = slug.trim();
  if (raw.isEmpty) return raw;

  // Common duplicate pattern from user-cloned screens:
  // <userId>-<base-slug>-<timestamp>
  final m = RegExp(r'^[A-Za-z0-9]{12,}-(.+)-\d{8,}$').firstMatch(raw);
  if (m == null) return raw;

  final candidate = (m.group(1) ?? '').trim();
  if (candidate.isEmpty) return raw;
  return candidate;
}

// ignore: unused_element (Signals discontinued; kept for reference)
String _buildSignalsIndex() {
  final buffer = StringBuffer();
  final now = DateTime.now();
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">');
  buffer.writeln('  <url>');
  buffer.writeln('    <loc>https://www.notabear.com/signals</loc>');
  buffer.writeln('    <lastmod>${now.toIso8601String().split('T')[0]}</lastmod>');
  buffer.writeln('    <changefreq>daily</changefreq>');
  buffer.writeln('    <priority>0.5</priority>');
  buffer.writeln('  </url>');
  buffer.writeln('</urlset>');
  return buffer.toString();
}

// ignore: unused_element (Signals discontinued; kept for reference)
String _buildSignalsUrlsetFromItems(List<Map<String, dynamic>> items) {
  final buffer = StringBuffer();
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">');
  for (final it in items) {
    String slug = (it['slug'] ?? it['url'] ?? it['path'] ?? it['id'] ?? '').toString();
    if (slug.isEmpty) continue;
    String loc;
    if (slug.startsWith('http')) {
      loc = slug;
    } else if (slug.startsWith('/')) {
      loc = 'https://www.notabear.com' + slug;
    } else {
      // prefer /signals/<slug> if slug looks like id or slug
      loc = slug.startsWith('signals/') ? 'https://www.notabear.com/' + slug : 'https://www.notabear.com/signals/' + slug;
    }
    buffer.writeln('  <url>');
    buffer.writeln('    <loc>$loc</loc>');
    final date = (it['updated_at'] ?? it['created_at'] ?? '').toString();
    if (date.isNotEmpty) {
      try {
        final dt = DateTime.parse(date);
        buffer.writeln('    <lastmod>${dt.toIso8601String().split('T')[0]}</lastmod>');
      } catch (_) {}
    }
    buffer.writeln('    <changefreq>daily</changefreq>');
    buffer.writeln('    <priority>0.5</priority>');
    buffer.writeln('  </url>');
  }
  buffer.writeln('</urlset>');
  return buffer.toString();
}

// ignore: unused_element (Signals discontinued; kept for reference)
Future<List<Map<String, dynamic>>> _fetchSignalsList(String host, String base) async {
  const pageSize = 100;
  const maxPages = 30;
  final out = <Map<String, dynamic>>[];
  final seen = <String>{};

  try {
    final cleanHost = host.replaceFirst(RegExp(r'/+$'), '');
    final cleanBase = base.startsWith('/') ? base : '/$base';
    final client = HttpClient();
    for (var page = 1; page <= maxPages; page++) {
      final uri = Uri.parse('$cleanHost$cleanBase/signals?page=$page&limit=$pageSize');
      final req = await client.getUrl(uri);
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode != 200) break;

      final decoded = jsonDecode(body);
      List<dynamic> list;
      if (decoded is Map && decoded['data'] is List) {
        list = decoded['data'] as List<dynamic>;
      } else if (decoded is List) {
        list = decoded;
      } else {
        break;
      }

      if (list.isEmpty) break;
      for (final e in list) {
        if (e is! Map) continue;
        final m = Map<String, dynamic>.from(e);
        final key = (_extractSignalSlug(m) ?? m['id'] ?? '').toString();
        if (key.isEmpty || seen.add(key)) out.add(m);
      }

      int? totalPages;
      if (decoded is Map) {
        final raw = decoded['totalPages'] ?? decoded['total_pages'];
        if (raw is int) totalPages = raw;
        if (raw is String) totalPages = int.tryParse(raw);
      }
      if (totalPages != null && page >= totalPages) break;
      if (list.length < pageSize) break;
    }
    client.close(force: true);
  } catch (e) {
    stderr.writeln('Signals fetch error: $e');
  }
  return out;
}

String? _extractSignalSlug(Map<String, dynamic> it) {
  final candidates = [it['slug'], it['path'], it['url'], it['signal_slug'], it['id']];
  for (final c in candidates) {
    final v = (c ?? '').toString().trim();
    if (v.isEmpty) continue;
    if (v.startsWith('/signals/')) return v.substring('/signals/'.length);
    if (v.startsWith('signals/')) return v.substring('signals/'.length);
    if (v.startsWith('http')) {
      final u = Uri.tryParse(v);
      if (u != null && u.pathSegments.isNotEmpty) return u.pathSegments.last;
    }
    return v;
  }
  return null;
}

String _extractSignalWhy(Map<String, dynamic> it) {
  final fields = [
    it['why'],
    it['reason'],
    it['rationale'],
    it['insight'],
    it['description'],
    it['summary'],
  ];
  for (final f in fields) {
    final v = (f ?? '').toString().trim();
    if (v.isNotEmpty) return v;
  }
  return 'Signal generated from market activity, indicator behavior, and rule-based screening criteria.';
}

// ignore: unused_element (Signals discontinued; kept for reference)
Future<void> _prerenderSignalPages(List<Map<String, dynamic>> signals, String webPath) async {
  final dir = Directory('$webPath/signals');
  if (!dir.existsSync()) dir.createSync(recursive: true);

  for (final s in signals) {
    final slug = _extractSignalSlug(s);
    if (slug == null || slug.isEmpty) continue;
    final titleRaw = (s['title'] ?? s['name'] ?? s['ticker'] ?? slug).toString().trim();
    final title = titleRaw.isEmpty ? slug : titleRaw;
    final why = _extractSignalWhy(s);
    final safeSlug = slug.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '-');
    final outDir = Directory('${dir.path}/$safeSlug');
    if (!outDir.existsSync()) outDir.createSync(recursive: true);
    final out = File('${outDir.path}/index.html');
    out.writeAsStringSync(_buildSignalPrerenderHtml(title, why, safeSlug));
  }
}

String _buildSignalPrerenderHtml(String title, String why, String slug) {
  final safeTitle = _escapeHtml(title);
  final safeWhy = _escapeHtml(why);
  final url = 'https://www.notabear.com/signals/$slug';
  return '''<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$safeTitle Signal - Notabear</title>
  <meta name="description" content="$safeWhy" />
  <link rel="canonical" href="$url" />
  <meta name="robots" content="index,follow" />
</head>
<body>
  <main>
    <h1>$safeTitle</h1>
    <p>$safeWhy</p>
    <p>Explore more signals at <a href="https://www.notabear.com/signals">/signals</a> and stock screeners at <a href="https://www.notabear.com/screens">/screens</a>.</p>
  </main>
</body>
</html>
''';
}

String _makeAbsolute(String slug) {
  if (slug.startsWith('http')) return slug;
  // assume slug is path or plain slug; ensure starts with '/screens/'
  if (slug.startsWith('/')) {
    if (slug.startsWith('/news')) return 'https://www.notabear.com' + slug;
    return 'https://www.notabear.com' + (slug.startsWith('/screens') ? slug : '/screens/' + slug.replaceFirst('/', ''));
  }
  // if slug looks like news (starts with news-), route under /news/<slug>
  if (slug.startsWith('news/') || slug.startsWith('news-')) return 'https://www.notabear.com/news/' + slug.split('/').last;
  return 'https://www.notabear.com/screens/' + slug;
}

String _makeImageUrl(String image, String baseUrl) {
  final img = image.toString();
  if (img.isEmpty) return '';
  // Absolute URL already
  if (img.startsWith('http')) return img;
  // If looks like an image key (no slash or contains hyphens), use backend image API
  if (!img.contains('/') || img.contains('-')) {
    final cleanBase = baseUrl.replaceAll(RegExp(r'/+\$'), '');
    return cleanBase.replaceAll(RegExp(r'/+\$'), '') + '/api/v1/news/image/' + img;
  }
  // If path starting with '/', resolve to site
  if (img.startsWith('/')) return 'https://www.notabear.com' + img;
  // Fallback: treat as relative path on site
  return 'https://www.notabear.com/' + img;
}

Future<List<String>> _readPopularSlugs(String path) async {
  try {
    final txt = await File(path).readAsString();
    // keys can include hyphens, underscores and numbers; be defensive about null groups
    // Use a raw triple-quoted string so the pattern can include both quote types safely.
    final regex = RegExp(r'''["']([a-zA-Z0-9_\-]+)["']\s*:\s*\{''');
    final matches = regex.allMatches(txt);
    return matches.map((m) => m.group(1)).whereType<String>().toList();
  } catch (_) {
    return [];
  }
}

// ignore: unused_element (News discontinued; kept for reference)
Future<List<Map<String, dynamic>>> _fetchNewsList(String baseUrl) async {
  const pageSize = 100;
  const maxPages = 50;
  final all = <Map<String, dynamic>>[];
  final seen = <String>{};

  try {
    final client = HttpClient();
    for (var page = 1; page <= maxPages; page++) {
      final uri = Uri.parse('$baseUrl/api/v1/news?page=$page&limit=$pageSize');
      final req = await client.getUrl(uri);
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();

      if (res.statusCode != 200) {
        stderr.writeln('News fetch failed on page $page: ${res.statusCode}');
        break;
      }

      final decoded = jsonDecode(body);
      final pageItems = _extractNewsItems(decoded);
      if (pageItems.isEmpty) break;

      for (final e in pageItems) {
        final item = Map<String, dynamic>.from(e as Map);
        final key = (item['id'] ?? item['_id'] ?? item['slug'] ?? item['article_slug'] ?? item['url'] ?? '').toString();
        if (key.isEmpty || seen.add(key)) {
          all.add(item);
        }
      }

      final totalPages = _extractTotalPages(decoded);
      if (totalPages != null && page >= totalPages) break;
      if (pageItems.length < pageSize) break;
    }
    client.close(force: true);
  } catch (e) {
    stderr.writeln('News fetch error: $e');
  }
  return all;
}

List<dynamic> _extractNewsItems(dynamic decoded) {
  if (decoded is List) return decoded;
  if (decoded is Map) {
    final direct = decoded['data'];
    if (direct is List) return direct;
    if (direct is Map) {
      final nested = direct['data'] ?? direct['items'] ?? direct['results'];
      if (nested is List) return nested;
    }
  }
  return const [];
}

int? _extractTotalPages(dynamic decoded) {
  int? asInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }

  if (decoded is! Map) return null;

  final direct = asInt(decoded['totalPages'] ?? decoded['total_pages']);
  if (direct != null) return direct;

  final data = decoded['data'];
  if (data is Map) {
    return asInt(data['totalPages'] ?? data['total_pages']);
  }

  return null;
}

String _buildFinanceKeywords(Map<String, dynamic> it, String title) {
  final keywords = <String>[];
  final seen = <String>{};

  void addTerm(String term) {
    final clean = term.trim().toLowerCase();
    if (clean.isEmpty || clean.length < 3) return;
    if (seen.add(clean)) keywords.add(term.trim());
  }

  void addFromField(dynamic value) {
    if (value == null) return;
    if (value is List) {
      for (final v in value) {
        addFromField(v);
      }
      return;
    }
    final text = value.toString();
    if (text.isEmpty) return;
    final parts = text.split(RegExp(r'[,|#]'));
    for (final p in parts) {
      addTerm(p);
    }
  }

  addFromField(it['keywords']);
  addFromField(it['tags']);
  addFromField(it['category']);
  addFromField(it['topic']);

  if (title.isNotEmpty) {
    final words = title
        .replaceAll(RegExp(r"[^A-Za-z0-9\s]"), ' ')
        .split(RegExp(r"\s+"))
        .where((w) => w.length > 3)
        .toList();
    for (final w in words.take(12)) {
      addTerm(w);
    }
  }

  // Keep finance intent present without keyword stuffing.
  const financeDefaults = ['finance', 'stock market', 'investing'];
  for (final kw in financeDefaults) {
    addTerm(kw);
  }

  return keywords.take(10).join(', ');
}

/// Fetch screen details from API by slug. Returns null if not found.
Future<Map<String, dynamic>?> _fetchScreenBySlug(String baseUrl, String slug) async {
  try {
    final uri = Uri.parse('$baseUrl/api/v1/screen/$slug');
    final client = HttpClient();
    final req = await client.getUrl(uri);
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode == 200) {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded.containsKey('data')) {
        final data = decoded['data'];
        if (data is Map) return Map<String, dynamic>.from(data);
        if (data is List && data.isNotEmpty) return Map<String, dynamic>.from(data.first as Map);
      }
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
  } catch (e) {
    stderr.writeln('Screen fetch error for $slug: $e');
  }
  return null;
}

Future<void> _prerenderPopularScreens(String baseUrl, List<String> popularSlugs, String webPath) async {
  if (popularSlugs.isEmpty) return;
  final screensDir = Directory('$webPath/screens');
  if (!screensDir.existsSync()) screensDir.createSync(recursive: true);

  for (final slug in popularSlugs) {
    try {
      final data = await _fetchScreenBySlug(baseUrl, slug);
      final title = (data?['title'] ?? slug.replaceAll(RegExp(r'[-_]'), ' ')).toString();
      final description = (data?['description'] ?? data?['summary'] ?? '').toString();
      final rawImage = (data?['image_url'] ?? data?['image'] ?? '/Logo.png').toString();
      final image = _makeImageUrl(rawImage, baseUrl);
      final pageHtml = _buildPrerenderHtml(title, description, image, 'https://www.notabear.com/screens/$slug');
      final outDir = Directory('${screensDir.path}/$slug');
      if (!outDir.existsSync()) outDir.createSync(recursive: true);
      final outFile = File('${outDir.path}/index.html');
      outFile.writeAsStringSync(pageHtml);
    } catch (e) {
      stderr.writeln('Failed to prerender $slug: $e');
    }
  }
}

String _buildPrerenderHtml(String title, String description, String image, String url) {
  final safeTitle = _escapeHtml(title);
  final safeDesc = _escapeHtml(description.isEmpty ? '$title — Notabear' : description);
  final safeImage = image.startsWith('http') ? image : 'https://www.notabear.com${image.startsWith('/') ? '' : '/'}$image';
  final jsonLd = jsonEncode({
    '@context': 'https://schema.org',
    '@type': 'WebPage',
    'name': title,
    'description': description,
    'url': url,
    'publisher': {'@type': 'Organization', 'name': 'Notabear', 'logo': {'@type': 'ImageObject', 'url': safeImage}}
  });

  return '''<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$safeTitle</title>
  <meta name="description" content="$safeDesc" />
  <meta property="og:title" content="$safeTitle" />
  <meta property="og:description" content="$safeDesc" />
  <meta property="og:image" content="$safeImage" />
  <meta property="og:url" content="$url" />
  <meta name="twitter:card" content="summary_large_image" />
  <meta name="twitter:image" content="$safeImage" />
  <script type="application/ld+json">$jsonLd</script>
</head>
<body>
  <script>
    // Redirect to app route so SPA takes over after crawler reads meta tags.
    window.location.replace('$url');
  </script>
  <noscript>
    <h1>$safeTitle</h1>
    <p>$safeDesc</p>
  </noscript>
</body>
</html>
''';
}

String _escapeHtml(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;').replaceAll("'", '&#39;');

String _buildSitemapIndex(List<String> files) {
  final buffer = StringBuffer();
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<sitemapindex xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');
  final now = DateTime.now().toIso8601String().split('T')[0]; // Date only format like screener.in
  for (final f in files) {
    buffer.writeln('  <sitemap>');
    buffer.writeln('    <loc>https://www.notabear.com/$f</loc>');
    buffer.writeln('    <lastmod>$now</lastmod>');
    buffer.writeln('  </sitemap>');
  }
  buffer.writeln('</sitemapindex>');
  return buffer.toString();
}

// ignore: unused_element (News discontinued; kept for reference)
String _buildNewsUrlset(List<Map<String, dynamic>> items) {
  final buffer = StringBuffer();
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:news="http://www.google.com/schemas/sitemap-news/0.9">');
  for (final it in items) {
    final slug = (it['slug'] ?? it['url'] ?? it['article_slug'] ?? '').toString();
    if (slug.isEmpty) continue;
    // Build news URL properly: /news/<slug>
    String loc;
    if (slug.startsWith('http')) {
      loc = slug;
    } else if (slug.startsWith('/')) {
      loc = 'https://www.notabear.com' + slug;
    } else {
      loc = 'https://www.notabear.com/news/' + slug;
    }
    final title = (it['title'] ?? it['headline'] ?? '').toString();
    final rawDate = (it['published_at'] ?? it['created_at'] ?? it['updated_at'] ?? '').toString();
    String pubDate = '';
    if (rawDate.isNotEmpty) {
      try {
        final dt = DateTime.parse(rawDate).toUtc();
        pubDate = dt.toIso8601String();
      } catch (_) {}
    }
    final keywords = _buildFinanceKeywords(it, title);

    buffer.writeln('  <url>');
    buffer.writeln('    <loc>$loc</loc>');
    buffer.writeln('    <news:news>');
    buffer.writeln('      <news:publication>');
    buffer.writeln('        <news:name>Notabear</news:name>');
    buffer.writeln('        <news:language>en</news:language>');
    buffer.writeln('      </news:publication>');
    if (pubDate.isNotEmpty) buffer.writeln('      <news:publication_date>$pubDate</news:publication_date>');
    if (title.isNotEmpty) buffer.writeln('      <news:title>${_escapeXml(title)}</news:title>');
    if (keywords.isNotEmpty) buffer.writeln('      <news:keywords>${_escapeXml(keywords)}</news:keywords>');
    buffer.writeln('    </news:news>');
    buffer.writeln('  </url>');
  }
  buffer.writeln('</urlset>');
  return buffer.toString();
}

String _escapeXml(String s) {
  return s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;').replaceAll("'", '&apos;');
}

String _buildStaticSitemap() {
  final now = DateTime.now().toIso8601String().split('T')[0];
  return '''<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">
  <url>
    <loc>https://www.notabear.com/</loc>
    <lastmod>$now</lastmod>
    <changefreq>daily</changefreq>
    <priority>1.0</priority>
  </url>
  <url>
    <loc>https://www.notabear.com/screens</loc>
    <lastmod>$now</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.8</priority>
  </url>
  <!-- Removed: Signals discontinued
  <url>
    <loc>https://www.notabear.com/signals</loc>
    <lastmod>$now</lastmod>
    <changefreq>daily</changefreq>
    <priority>0.8</priority>
  </url>
  -->
  <url>
    <loc>https://www.notabear.com/company</loc>
    <lastmod>$now</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.6</priority>
  </url>
  <url>
    <loc>https://www.notabear.com/about</loc>
    <lastmod>$now</lastmod>
    <changefreq>monthly</changefreq>
    <priority>0.7</priority>
  </url>
  <url>
    <loc>https://www.notabear.com/learn</loc>
    <lastmod>$now</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.7</priority>
  </url>
  <url>
    <loc>https://www.notabear.com/learn/what-is-stock-screener</loc>
    <lastmod>$now</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.7</priority>
  </url>
  <url>
    <loc>https://www.notabear.com/learn/how-to-use-stock-screener</loc>
    <lastmod>$now</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.7</priority>
  </url>
  <url>
    <loc>https://www.notabear.com/learn/finance-news-for-investors</loc>
    <lastmod>$now</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.7</priority>
  </url>
</urlset>
''';
}
