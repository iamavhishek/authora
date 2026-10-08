import 'package:http/http.dart' as http;

class ServiceIconLoader {
  static final _cache =
      <String, ({DateTime requestedAt, Future<String?> image})>{};

  static Future<String?> load(String url) {
    final cached = _cache[url];
    if (cached != null &&
        DateTime.now().difference(cached.requestedAt).inMinutes < 10) {
      return cached.image;
    }
    final image = fetch(url);
    _cache[url] = (requestedAt: DateTime.now(), image: image);
    return image;
  }

  static Future<String?> fetch(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200 || !response.body.contains('<svg')) {
        return null;
      }
      return response.body;
    } on Exception {
      return null;
    }
  }
}
