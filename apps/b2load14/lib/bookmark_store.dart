import 'package:flutter/foundation.dart';

import 'bookmark.dart';

/// In-memory store of bookmarks. Notifies listeners on every change.
class BookmarkStore extends ChangeNotifier {
  final List<Bookmark> _bookmarks = [];
  int _nextId = 0;

  List<Bookmark> get bookmarks => List.unmodifiable(_bookmarks);

  bool containsUrl(String rawUrl) {
    final url = normalize(rawUrl);
    if (url == null) return false;
    return _bookmarks.any((b) => b.url.toLowerCase() == url.toLowerCase());
  }

  /// Validates and normalizes [rawUrl], adds it, and returns true on success.
  ///
  /// Returns false when the input is empty or not a usable http(s) URL,
  /// or when an identical bookmark already exists.
  bool add(String rawUrl) {
    final url = normalize(rawUrl);
    if (url == null) return false;
    if (containsUrl(rawUrl)) return false;
    _bookmarks.add(Bookmark(id: 'bookmark-${_nextId++}', url: url));
    notifyListeners();
    return true;
  }

  void remove(String id) {
    final initialLength = _bookmarks.length;
    _bookmarks.removeWhere((b) => b.id == id);
    if (_bookmarks.length != initialLength) notifyListeners();
  }

  /// Returns the normalized URL, or null when the input is invalid.
  String? normalize(String rawUrl) {
    var candidate = rawUrl.trim();
    if (candidate.isEmpty) return null;
    final hasScheme = candidate.toLowerCase().startsWith('http://') ||
        candidate.toLowerCase().startsWith('https://');
    if (!hasScheme) candidate = 'https://$candidate';
    final uri = Uri.tryParse(candidate);
    if (uri == null || uri.host.isEmpty) return null;
    final scheme = uri.scheme.isEmpty ? 'https' : uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return null;
    return uri.replace(scheme: scheme).toString();
  }
}
