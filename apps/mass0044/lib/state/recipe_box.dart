import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe> seed = const []}) : _recipes = List.of(seed);

  final List<Recipe> _recipes;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void add(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) {
      return;
    }
    _recipes[index] = _recipes[index].copyWith(isFavorite: !_recipes[index].isFavorite);
    notifyListeners();
  }
}
