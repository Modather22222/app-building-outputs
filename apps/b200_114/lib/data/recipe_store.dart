import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = _seedRecipes();

  final List<Recipe> _recipes;
  int _nextId = 100;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  int get favoriteCount => _recipes.where((recipe) => recipe.isFavorite).length;

  Recipe? findById(int id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void toggleFavorite(int id) {
    final recipe = findById(id);
    if (recipe == null) {
      return;
    }
    recipe.isFavorite = !recipe.isFavorite;
    notifyListeners();
  }

  void addRecipe({
    required String title,
    required String emoji,
    required String description,
    required List<String> ingredients,
    required List<String> steps,
  }) {
    _recipes.insert(
      0,
      Recipe(
        id: _nextId++,
        title: title,
        emoji: emoji.isEmpty ? '🍽️' : emoji,
        description: description,
        ingredients: ingredients,
        steps: steps,
      ),
    );
    notifyListeners();
  }

  void removeRecipe(int id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }
}

List<Recipe> _seedRecipes() {
  return [
    Recipe(
      id: 1,
      title: 'Garlic Butter Pasta',
      emoji: '🍝',
      description: 'A 15-minute weeknight pasta tossed in garlicky butter.',
      ingredients: [
        '200 g spaghetti',
        '3 garlic cloves, minced',
        '50 g butter',
        'Grated parmesan',
        'A handful of parsley',
      ],
      steps: [
        'Boil the pasta in well-salted water until al dente.',
        'Melt the butter and gently fry the garlic until fragrant.',
        'Toss the pasta with butter, parmesan, and parsley, then serve.',
      ],
      isFavorite: true,
    ),
    Recipe(
      id: 2,
      title: 'Fluffy Pancakes',
      emoji: '🥞',
      description: 'Tall, tender pancakes for a slow weekend morning.',
      ingredients: [
        '150 g flour',
        '2 teaspoons baking powder',
        '1 egg',
        '200 ml milk',
        'Pinch of salt',
      ],
      steps: [
        'Whisk the dry ingredients together in a bowl.',
        'Beat in the egg and milk until just combined.',
        'Cook ladlefuls on a hot buttered pan until golden on both sides.',
      ],
      isFavorite: false,
    ),
    Recipe(
      id: 3,
      title: 'Garden Salad',
      emoji: '🥗',
      description: 'Crisp greens, tomatoes, and a bright lemon dressing.',
      ingredients: [
        'Mixed salad leaves',
        'Cherry tomatoes',
        'Cucumber',
        'Olive oil',
        'Lemon juice',
      ],
      steps: [
        'Wash and dry the leaves, then halve the tomatoes.',
        'Whisk olive oil, lemon juice, salt, and pepper.',
        'Toss everything together just before serving.',
      ],
      isFavorite: false,
    ),
    Recipe(
      id: 4,
      title: 'Hearty Lentil Soup',
      emoji: '🍲',
      description: 'A cozy one-pot soup that simmers while you relax.',
      ingredients: [
        '200 g red lentils',
        '1 onion, diced',
        '2 carrots, diced',
        '1 litre vegetable stock',
        'Cumin and paprika',
      ],
      steps: [
        'Soften the onion and carrots in a little oil.',
        'Add lentils, spices, and stock, then bring to a boil.',
        'Simmer for 25 minutes until thick and creamy.',
      ],
      isFavorite: true,
    ),
    Recipe(
      id: 5,
      title: 'Chocolate Chip Cookies',
      emoji: '🍪',
      description: 'Chewy centers, crisp edges, and plenty of chocolate.',
      ingredients: [
        '250 g flour',
        '150 g butter',
        '100 g brown sugar',
        '1 egg',
        '150 g chocolate chips',
      ],
      steps: [
        'Cream the butter and sugar, then beat in the egg.',
        'Fold in the flour and chocolate chips.',
        'Bake at 180°C for 10–12 minutes and cool on a rack.',
      ],
      isFavorite: false,
    ),
  ];
}
