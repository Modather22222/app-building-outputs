import 'package:flutter/foundation.dart';

import '../data/seed_recipes.dart';
import '../models/recipe.dart';

/// In-memory store of recipes. Notifies listeners on every mutation.
class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? initialRecipes})
      : _recipes = List.of(initialRecipes ?? seedRecipes);

  final List<Recipe> _recipes;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  Recipe? recipeById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) return;
    _recipes[index] = _recipes[index].copyWith(isFavorite: !_recipes[index].isFavorite);
    notifyListeners();
  }

  void add(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void remove(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }
}
