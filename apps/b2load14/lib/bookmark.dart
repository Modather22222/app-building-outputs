/// A single saved bookmark.
class Bookmark {
  const Bookmark({required this.id, required this.url});

  final String id;
  final String url;

  /// Best-effort display label derived from the URL (e.g. "example.com").
  String get host {
    final uri = Uri.tryParse(url);
    final host = uri?.host;
    if (host != null && host.isNotEmpty) return host;
    return url;
  }
}
