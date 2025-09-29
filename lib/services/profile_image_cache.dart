import 'dart:typed_data';

class ProfileImageCache {
  static final Map<String, Uint8List> _cache = {};

  static Uint8List? get(String url) => _cache[url];
  static void set(String url, Uint8List bytes) => _cache[url] = bytes;
  static void clear() => _cache.clear();
  static void remove(String url) => _cache.remove(url);
}
