import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/rss_service.dart';

enum NewsFilter { all, arabic, english }

enum NewsStatus { loading, ready, error }

typedef ArticleFetcher = Future<List<Article>> Function();

class NewsStore extends ChangeNotifier {
  NewsStore({ArticleFetcher? fetcher})
      : _fetch = fetcher ?? RssService().fetchAll;

  final ArticleFetcher _fetch;

  bool _loading = false;

  NewsStatus _status = NewsStatus.loading;
  NewsStatus get status => _status;

  List<Article> _articles = const [];
  List<Article> get articles => List.unmodifiable(_articles);

  String _query = '';
  String get query => _query;
  bool get hasQuery => _query.trim().isNotEmpty;

  NewsFilter _filter = NewsFilter.all;
  NewsFilter get filter => _filter;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  List<Article> get visibleArticles {
    final q = _query.trim().toLowerCase();
    return _articles.where((article) {
      if (_filter == NewsFilter.arabic && !article.isArabic) return false;
      if (_filter == NewsFilter.english && article.isArabic) return false;
      if (q.isEmpty) return true;
      return article.title.toLowerCase().contains(q) ||
          article.description.toLowerCase().contains(q) ||
          article.source.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _status = NewsStatus.loading;
    notifyListeners();
    try {
      final fresh = await _fetch();
      _articles = fresh;
      _status = NewsStatus.ready;
    } catch (_) {
      if (_articles.isEmpty) {
        _status = NewsStatus.error;
      } else {
        _status = NewsStatus.ready;
      }
    } finally {
      _loading = false;
    }
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setFilter(NewsFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    notifyListeners();
  }
}
