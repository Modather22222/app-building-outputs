import 'package:flutter/foundation.dart';

import '../data/recipes.dart';
import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? recipes})
      : _recipes = List<Recipe>.unmodifiable(recipes ?? sampleRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  String _query = '';
  String _category = 'All';
  bool _favoritesOnly = false;

  List<Recipe> get recipes => _recipes;
  String get query => _query;
  String get category => _category;
  bool get favoritesOnly => _favoritesOnly;
  int get favoriteCount => _favoriteIds.length;
  bool get hasActiveFilters =>
      _query.isNotEmpty || _category != 'All' || _favoritesOnly;

  List<String> get categories {
    final values = <String>{'All'};
    for (final recipe in _recipes) {
      values.add(recipe.category);
    }
    return values.toList(growable: false);
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.remove(id)) {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    if (_category == value) {
      return;
    }
    _category = value;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _category = 'All';
    _favoritesOnly = false;
    notifyListeners();
  }

  List<Recipe> get visibleRecipes {
    final needle = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      if (_favoritesOnly && !_favoriteIds.contains(recipe.id)) {
        return false;
      }
      if (_category != 'All' && recipe.category != _category) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      final haystack = <String>[
        recipe.name,
        recipe.category,
        recipe.description,
        ...recipe.ingredients,
      ].join(' ').toLowerCase();
      return haystack.contains(needle);
    }).toList(growable: false);
  }
}
