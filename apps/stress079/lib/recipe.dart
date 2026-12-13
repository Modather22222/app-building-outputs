import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String emoji;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  Recipe copyWith({bool? isFavorite}) => Recipe(
        id: id,
        title: title,
        emoji: emoji,
        description: description,
        ingredients: ingredients,
        steps: steps,
        isFavorite: isFavorite ?? this.isFavorite,
      );
}

/// In-memory state for the recipe box.
class RecipeBox extends ChangeNotifier {
  RecipeBox() : _recipes = List.of(_seedRecipes);

  final List<Recipe> _recipes;
  int _nextId = 1;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  Recipe? byId(String id) {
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
        id: 'recipe-${_nextId++}',
        title: title,
        emoji: emoji.isEmpty ? '🍽️' : emoji,
        description: description.isEmpty ? 'A brand new recipe.' : description,
        ingredients: ingredients,
        steps: steps,
      ),
    );
    notifyListeners();
  }

  static const List<Recipe> _seedRecipes = [
    Recipe(
      id: 'seed-1',
      title: 'Miso Salmon Bowl',
      emoji: '🍣',
      description: 'Flaky salmon over rice with a savory miso glaze.',
      ingredients: [
        '2 salmon fillets',
        '2 tbsp white miso paste',
        '1 tbsp soy sauce',
        '1 tsp honey',
        '2 cups cooked sushi rice',
        '1 scallion, sliced',
      ],
      steps: [
        'Whisk miso, soy sauce, and honey into a glaze.',
        'Sear the salmon skin-side down for 4 minutes, then flip and cook 2 minutes more.',
        'Brush with the glaze during the last minute of cooking.',
        'Serve over warm rice and top with scallions.',
      ],
    ),
    Recipe(
      id: 'seed-2',
      title: 'Avocado Toast Deluxe',
      emoji: '🥑',
      description: 'Crunchy sourdough, creamy avocado, and a jammy egg.',
      ingredients: [
        '2 slices sourdough bread',
        '1 ripe avocado',
        '2 eggs',
        '1 tsp chili flakes',
        'Juice of half a lemon',
        'Salt and pepper',
      ],
      steps: [
        'Boil the eggs for 7 minutes, then chill in cold water and peel.',
        'Toast the bread until golden and crisp.',
        'Mash avocado with lemon juice, salt, and pepper.',
        'Spread the avocado on the toast, top with sliced eggs and chili flakes.',
      ],
    ),
    Recipe(
      id: 'seed-3',
      title: 'Spaghetti Aglio e Olio',
      emoji: '🍝',
      description: 'A five-ingredient Roman classic ready in 15 minutes.',
      ingredients: [
        '200g spaghetti',
        '4 garlic cloves, thinly sliced',
        '5 tbsp olive oil',
        '1 tsp red pepper flakes',
        'Fresh parsley, chopped',
      ],
      steps: [
        'Cook the spaghetti in salted water until al dente.',
        'Warm the oil with garlic over low heat until just golden.',
        'Add pepper flakes and a splash of pasta water.',
        'Toss the drained pasta in the oil and finish with parsley.',
      ],
    ),
    Recipe(
      id: 'seed-4',
      title: 'Black Bean Tacos',
      emoji: '🌮',
      description: 'Smoky spiced beans with a quick lime slaw.',
      ingredients: [
        '1 can black beans, drained',
        '1 tsp smoked paprika',
        '1 tsp cumin',
        '8 small corn tortillas',
        '1/2 cabbage, shredded',
        '1 lime',
      ],
      steps: [
        'Toss the cabbage with lime juice and a pinch of salt.',
        'Warm the beans with paprika and cumin, mashing lightly.',
        'Char the tortillas in a dry skillet.',
        'Fill with beans, top with slaw, and serve.',
      ],
    ),
    Recipe(
      id: 'seed-5',
      title: 'Chocolate Mug Cake',
      emoji: '🍫',
      description: 'A ninety-second single-serve chocolate fix.',
      ingredients: [
        '4 tbsp flour',
        '4 tbsp sugar',
        '2 tbsp cocoa powder',
        '3 tbsp milk',
        '2 tbsp neutral oil',
        'A pinch of baking soda',
      ],
      steps: [
        'Stir the dry ingredients together in a large mug.',
        'Whisk in milk and oil until smooth.',
        'Microwave on high for 75 seconds.',
        'Let cool for a minute before eating.',
      ],
    ),
  ];
}
