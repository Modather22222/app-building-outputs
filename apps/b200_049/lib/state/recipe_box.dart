import 'package:flutter/foundation.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? initialRecipes})
    : _recipes = List<Recipe>.unmodifiable(initialRecipes ?? sampleRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  RecipeCategory? _category;
  bool _favoritesOnly = false;
  String _query = '';

  List<Recipe> get allRecipes => _recipes;
  int get recipeCount => _recipes.length;
  int get favoriteCount => _favoriteIds.length;
  String get query => _query;
  RecipeCategory? get category => _category;
  bool get favoritesOnly => _favoritesOnly;
  bool get hasActiveFilter =>
      _query.trim().isNotEmpty || _category != null || _favoritesOnly;

  List<Recipe> get visibleRecipes {
    final String needle = _query.trim().toLowerCase();
    return _recipes
        .where((Recipe recipe) {
          if (_favoritesOnly && !_favoriteIds.contains(recipe.id)) {
            return false;
          }
          if (_category != null && recipe.category != _category) {
            return false;
          }
          if (needle.isEmpty) {
            return true;
          }
          final String searchable = <String>[
            recipe.name,
            recipe.summary,
            recipe.category.label,
            ...recipe.ingredients,
          ].join(' ').toLowerCase();
          return searchable.contains(needle);
        })
        .toList(growable: false);
  }

  bool isFavorite(String recipeId) => _favoriteIds.contains(recipeId);

  void toggleFavorite(String recipeId) {
    if (!_favoriteIds.remove(recipeId)) {
      _favoriteIds.add(recipeId);
    }
    notifyListeners();
  }

  void setQuery(String value) {
    if (value == _query) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void setCategory(RecipeCategory? value) {
    if (_category == value && !_favoritesOnly) {
      return;
    }
    _category = value;
    _favoritesOnly = false;
    notifyListeners();
  }

  void toggleFavoritesFilter() {
    _favoritesOnly = !_favoritesOnly;
    if (_favoritesOnly) {
      _category = null;
    }
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilter) {
      return;
    }
    _query = '';
    _category = null;
    _favoritesOnly = false;
    notifyListeners();
  }
}
