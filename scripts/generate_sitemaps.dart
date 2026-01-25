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
    final fileName = 'sitemap_screens_${i + 1}.xml';
    final file = File('${webDir.path}/$fileName');
    final content = _buildUrlset(chunks[i]);
    file.writeAsStringSync(content);
    generated.add(fileName);
    stdout.writeln('Wrote ${file.path} (${chunks[i].length} items)');
  }

  // Fetch news list and write news sitemaps
  final news = await _fetchNewsList(baseUrl);
  if (news.isNotEmpty) {
    final newsChunks = <List<Map<String, dynamic>>>[];
    for (var i = 0; i < news.length; i += 1000) {
      newsChunks.add(news.sublist(i, (i + 1000).clamp(0, news.length)));
    }
    for (var i = 0; i < newsChunks.length; i++) {
      final fileName = 'sitemap_news_${i + 1}.xml';
      final file = File('${webDir.path}/$fileName');
      final content = _buildNewsUrlset(newsChunks[i]);
      file.writeAsStringSync(content);
      generated.add(fileName);
      stdout.writeln('Wrote ${file.path} (${newsChunks[i].length} news items)');
    }
  }

  // write root sitemap (includes homepage) as sitemap_index.xml referencing all generated
  final indexFile = File('${webDir.path}/sitemap_index.xml');
  indexFile.writeAsStringSync(_buildSitemapIndex(generated));
  stdout.writeln('Wrote ${indexFile.path}');

  // Also write a simple primary sitemap.xml that lists homepage and points to index
  final primary = File('${webDir.path}/sitemap.xml');
  primary.writeAsStringSync(_buildPrimarySitemap());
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

String _buildUrlset(List<Map<String, dynamic>> items) {
  final buffer = StringBuffer();
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');
  for (final it in items) {
    final slug = (it['slug'] ?? it['url'] ?? '').toString();
    if (slug.isEmpty) continue;
    final loc = _makeAbsolute(slug);
    buffer.writeln('  <url>');
    buffer.writeln('    <loc>$loc</loc>');
    final date = (it['updated_at'] ?? it['created_at'] ?? '').toString();
    if (date.isNotEmpty) {
      // try to format to ISO 8601 date only
      try {
        final dt = DateTime.parse(date);
        buffer.writeln('    <lastmod>${dt.toIso8601String()}</lastmod>');
      } catch (_) {
        // ignore
      }
    }
    buffer.writeln('    <changefreq>weekly</changefreq>');
    buffer.writeln('    <priority>0.8</priority>');
    buffer.writeln('  </url>');
  }
  buffer.writeln('</urlset>');
  return buffer.toString();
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

Future<List<Map<String, dynamic>>> _fetchNewsList(String baseUrl) async {
  try {
    // try common list endpoints
    final uri = Uri.parse('$baseUrl/api/v1/news?page=1&limit=10000');
    final client = HttpClient();
    final req = await client.getUrl(uri);
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode == 200) {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded.containsKey('data')) {
        final list = decoded['data'] as List<dynamic>;
        return List<Map<String, dynamic>>.from(list.map((e) => Map<String, dynamic>.from(e as Map)));
      }
      if (decoded is List) return List<Map<String, dynamic>>.from(decoded.map((e) => Map<String, dynamic>.from(e as Map)));
    }
  } catch (e) {
    stderr.writeln('News fetch error: $e');
  }
  return [];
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
      final image = (data?['image_url'] ?? data?['image'] ?? '/Logo.png').toString();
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
  final now = DateTime.now().toIso8601String();
  for (final f in files) {
    buffer.writeln('  <sitemap>');
    buffer.writeln('    <loc>https://www.notabear.com/$f</loc>');
    buffer.writeln('    <lastmod>$now</lastmod>');
    buffer.writeln('  </sitemap>');
  }
  buffer.writeln('</sitemapindex>');
  return buffer.toString();
}

String _buildNewsUrlset(List<Map<String, dynamic>> items) {
  final buffer = StringBuffer();
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:news="http://www.google.com/schemas/sitemap-news/0.9">');
  for (final it in items) {
    final slug = (it['slug'] ?? it['url'] ?? it['article_slug'] ?? '').toString();
    if (slug.isEmpty) continue;
    final loc = _makeAbsolute(slug);
    final title = (it['title'] ?? it['headline'] ?? '').toString();
    final rawDate = (it['published_at'] ?? it['created_at'] ?? it['updated_at'] ?? '').toString();
    String pubDate = '';
    if (rawDate.isNotEmpty) {
      try {
        final dt = DateTime.parse(rawDate).toUtc();
        pubDate = dt.toIso8601String();
      } catch (_) {}
    }
    // keywords: prefer explicit field, else derive from tags or title
    String keywords = '';
    if (it.containsKey('keywords')) keywords = (it['keywords'] ?? '').toString();
    if (keywords.isEmpty && it.containsKey('tags')) keywords = (it['tags'] ?? '').toString();
    if (keywords.isEmpty && title.isNotEmpty) {
      // derive simple keywords from title (remove short words)
      final words = title.replaceAll(RegExp(r"[^A-Za-z0-9\s]"), ' ').split(RegExp(r"\s+")).where((w) => w.length > 3).toList();
      keywords = words.take(10).join(', ');
    }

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

String _buildPrimarySitemap() {
  final now = DateTime.now().toIso8601String();
  return '''<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url>
    <loc>https://www.notabear.com/</loc>
    <changefreq>daily</changefreq>
    <priority>1.0</priority>
    <lastmod>$now</lastmod>
  </url>
</urlset>
''';
}
