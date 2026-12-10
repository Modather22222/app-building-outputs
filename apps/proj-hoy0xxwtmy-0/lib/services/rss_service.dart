import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../models/article.dart';

class FeedSource {
  const FeedSource(this.url, this.source, this.language);

  final String url;
  final String source;
  final String language;
}

class RssService {
  static const List<FeedSource> feeds = [
    FeedSource('https://feeds.bbci.co.uk/arabic/rss.xml', 'BBC عربي', 'ar'),
    FeedSource('https://www.france24.com/ar/rss', 'France 24', 'ar'),
    FeedSource('https://feeds.bbci.co.uk/news/world/rss.xml', 'BBC World', 'en'),
    FeedSource('https://www.theguardian.com/world/rss', 'The Guardian', 'en'),
    FeedSource('https://feeds.npr.org/1001/rss.xml', 'NPR', 'en'),
  ];

  Future<List<Article>> fetchAll() async {
    final results = await Future.wait(
      feeds.map((feed) => fetchFeed(feed).catchError((Object _) => <Article>[])),
    );
    final articles = <Article>[];
    final seen = <String>{};
    for (final list in results) {
      for (final article in list) {
        final key = article.link.isEmpty
            ? '${article.source}::${article.title}'
            : article.link;
        if (seen.add(key)) {
          articles.add(article);
        }
      }
    }
    articles.sort((a, b) {
      final aDate = a.publishedAt;
      final bDate = b.publishedAt;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });
    return articles;
  }

  Future<List<Article>> fetchFeed(FeedSource feed) async {
    final response = await http.get(
      Uri.parse(feed.url),
      headers: const {
        'User-Agent': 'Mozilla/5.0 (compatible; Newsy/1.0; +https://newsy.app)',
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load ${feed.url}: ${response.statusCode}');
    }
    final body = utf8.decode(response.bodyBytes, allowMalformed: true);
    return parseRss(body, feed);
  }

  List<Article> parseRss(String xmlText, FeedSource feed) {
    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(xmlText);
    } on XmlException {
      return const [];
    }
    final items = <XmlElement>[
      ...doc.findAllElements('item'),
      ...doc.findAllElements('entry'),
    ];
    final articles = <Article>[];
    for (final item in items) {
      final rawDescription = _textOf(
        item,
        const ['description', 'summary', 'content:encoded', 'content'],
      );
      final title = _clean(_textOf(item, const ['title']));
      if (title.isEmpty) continue;
      articles.add(Article(
        title: title,
        description: _clean(rawDescription),
        link: _linkOf(item),
        imageUrl: _imageOf(item) ?? _imageFromHtml(rawDescription),
        source: feed.source,
        language: feed.language,
        publishedAt: _dateOf(item),
      ));
    }
    return articles;
  }

  String _textOf(XmlElement parent, List<String> names) {
    for (final child in parent.childElements) {
      for (final name in names) {
        if (child.name.local != name && child.name.qualified != name) continue;
        final text = child.innerText.trim();
        if (text.isNotEmpty) return text;
        final href = child.getAttribute('href');
        if (href != null && href.trim().isNotEmpty) return href.trim();
        break;
      }
    }
    return '';
  }

  String _linkOf(XmlElement item) {
    for (final child in item.childElements) {
      if (child.name.local == 'link' || child.name.qualified == 'link') {
        final href = child.getAttribute('href');
        if (href != null && href.trim().isNotEmpty) return href.trim();
        final text = child.innerText.trim();
        if (text.isNotEmpty) return text;
      }
    }
    final guid = _firstByName(item, const ['guid', 'id']);
    return guid?.innerText.trim() ?? '';
  }

  XmlElement? _firstByName(XmlElement parent, List<String> names) {
    for (final child in parent.childElements) {
      for (final name in names) {
        if (child.name.local == name || child.name.qualified == name) {
          return child;
        }
      }
    }
    return null;
  }

  String? _imageOf(XmlElement item) {
    for (final child in item.childElements) {
      final local = child.name.local;
      if (local == 'content' || local == 'thumbnail') {
        final url = child.getAttribute('url');
        final medium = child.getAttribute('medium') ?? '';
        final type = child.getAttribute('type') ?? '';
        final isImage =
            medium == 'image' || type.startsWith('image') || local == 'thumbnail';
        if (url != null && url.isNotEmpty && isImage) {
          return _normalizeUrl(url);
        }
      }
      if (local == 'enclosure') {
        final url = child.getAttribute('url');
        final type = child.getAttribute('type') ?? '';
        if (url != null && url.isNotEmpty && !type.startsWith('audio')) {
          return _normalizeUrl(url);
        }
      }
      if (local == 'image') {
        for (final sub in child.childElements) {
          if (sub.name.local == 'url' && sub.innerText.trim().isNotEmpty) {
            return _normalizeUrl(sub.innerText.trim());
          }
        }
      }
    }
    return null;
  }

  static final RegExp _imgTag = RegExp(
    r'''<img[^>]*src\s*=\s*["']([^"']+)["']''',
    caseSensitive: false,
  );

  String? _imageFromHtml(String html) {
    final match = _imgTag.firstMatch(html);
    final src = match?.group(1);
    if (src == null || src.startsWith('data:')) return null;
    return _normalizeUrl(src);
  }

  String _normalizeUrl(String url) {
    if (url.startsWith('//')) return 'https:$url';
    return url;
  }

  String _clean(String raw) {
    var text = raw.replaceAll(RegExp(r'<[^>]*>'), ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  DateTime? _dateOf(XmlElement item) {
    final raw = _textOf(item, const ['pubDate', 'published', 'updated', 'date']);
    if (raw.isEmpty) return null;
    final candidate = raw.replaceFirst(RegExp(r'\s([+-]\d{4})$'), ' GMT');
    try {
      return HttpDate.parse(candidate);
    } on FormatException {
      return DateTime.tryParse(candidate);
    }
  }
}
