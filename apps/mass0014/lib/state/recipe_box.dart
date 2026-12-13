import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

/// In-memory state for the recipe box: seed data, search, and favorites.
class RecipeBox extends ChangeNotifier {
  RecipeBox() : _recipes = List.of(seedRecipes);

  final List<Recipe> _recipes;
  String _query = '';
  bool _showFavoritesOnly = false;

  List<Recipe> get recipes {
    Iterable<Recipe> result = _recipes;
    if (_showFavoritesOnly) {
      result = result.where((r) => r.isFavorite);
    }
    final query = _query.toLowerCase();
    if (query.isNotEmpty) {
      result = result.where(
        (r) =>
            r.title.toLowerCase().contains(query) ||
            r.tagline.toLowerCase().contains(query),
      );
    }
    return List.unmodifiable(result);
  }

  int get totalCount => _recipes.length;

  int get favoriteCount => _recipes.where((r) => r.isFavorite).length;

  bool get showFavoritesOnly => _showFavoritesOnly;

  String get query => _query;

  Recipe? byId(String id) {
    final index = _recipes.indexWhere((r) => r.id == id);
    return index == -1 ? null : _recipes[index];
  }

  void search(String query) {
    _query = query.trim();
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _showFavoritesOnly = !_showFavoritesOnly;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final recipe = _recipes[index];
    _recipes[index] = recipe.copyWith(isFavorite: !recipe.isFavorite);
    notifyListeners();
  }
}
