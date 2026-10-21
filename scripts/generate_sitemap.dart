import 'dart:io';

void main() {
  final origin = 'https://www.notabear.com';
  final today = DateTime.now().toIso8601String();
  // '/news' removed: News discontinued
  // '/signals' removed: Signals discontinued
  final staticPaths = ['/', '/screens', '/about', '/learn'];

  // Popular screen slugs mirrored from lib/SEO/SavedScreens/popular_screens.dart
  final popular = [
    'promoter-stake-increase-in-fundamentally-strong-companies',
    'oversold-stocks-as-per-rsi',
    'peter-lynch58-growth-at-reasonable-price-40garp41',
    'carl-icahn58-activist-value',
    'the-benjamin-graham-value-screener',
    'cigar-butt-by-warren-buffet',
  ];

  final buffer = StringBuffer();
  buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
  buffer.writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');

  for (final p in staticPaths) {
    buffer.writeln('  <url>');
    buffer.writeln('    <loc>${origin}${p}</loc>');
    buffer.writeln('    <lastmod>${today}</lastmod>');
    buffer.writeln('    <changefreq>daily</changefreq>');
    buffer.writeln('    <priority>0.8</priority>');
    buffer.writeln('  </url>');
  }

  for (final s in popular) {
    buffer.writeln('  <url>');
    buffer.writeln('    <loc>${origin}/screens/${s}</loc>');
    buffer.writeln('    <lastmod>${today}</lastmod>');
    buffer.writeln('    <changefreq>weekly</changefreq>');
    buffer.writeln('    <priority>0.9</priority>');
    buffer.writeln('  </url>');
  }

  buffer.writeln('</urlset>');

  final out = File('web/sitemap.xml');
  out.writeAsStringSync(buffer.toString());
  print('Wrote web/sitemap.xml with ${staticPaths.length + popular.length} entries');
}
