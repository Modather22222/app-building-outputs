import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = List<Recipe>.of(_seed);

  final List<Recipe> _recipes;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  List<Recipe> get favorites =>
      _recipes.where((recipe) => recipe.favorite).toList(growable: false);

  List<String> get categories {
    final set = <String>{};
    for (final recipe in _recipes) {
      set.add(recipe.category);
    }
    final list = set.toList()..sort();
    return ['All', ...list];
  }

  List<Recipe> byCategory(String category) {
    if (category == 'All') return recipes;
    return _recipes
        .where((recipe) => recipe.category == category)
        .toList(growable: false);
  }

  List<Recipe> search(String query, {String category = 'All'}) {
    final base = byCategory(category);
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return base;
    return base
        .where((recipe) =>
            recipe.title.toLowerCase().contains(trimmed) ||
            recipe.summary.toLowerCase().contains(trimmed) ||
            recipe.ingredients
                .any((item) => item.toLowerCase().contains(trimmed)))
        .toList(growable: false);
  }

  Recipe byId(String id) => _recipes.firstWhere((recipe) => recipe.id == id);

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) return;
    _recipes[index] = _recipes[index].copyWith(
      favorite: !_recipes[index].favorite,
    );
    notifyListeners();
  }

  static const List<Recipe> _seed = [
    Recipe(
      id: 'lemon-pasta',
      title: 'Lemon Garlic Pasta',
      emoji: '🍋',
      category: 'Dinner',
      minutes: 20,
      servings: 2,
      summary: 'Bright citrus, toasted garlic, and a glossy butter sauce.',
      ingredients: [
        '200 g spaghetti',
        '3 garlic cloves, thinly sliced',
        'Zest and juice of 1 lemon',
        '2 tbsp butter',
        '40 g grated parmesan',
        'Handful of parsley, chopped',
      ],
      steps: [
        'Boil the pasta in salted water until al dente, reserving a cup of water.',
        'Melt the butter and gently fry the garlic until golden.',
        'Toss in the pasta, lemon zest, juice, and a splash of pasta water.',
        'Finish with parmesan and parsley, then serve immediately.',
      ],
      favorite: true,
    ),
    Recipe(
      id: 'berry-pancakes',
      title: 'Fluffy Berry Pancakes',
      emoji: '🥞',
      category: 'Breakfast',
      minutes: 25,
      servings: 3,
      summary: 'Tall, tender pancakes piled high with warm berries.',
      ingredients: [
        '150 g flour',
        '2 tsp baking powder',
        '1 tbsp sugar',
        '1 egg',
        '180 ml milk',
        '150 g mixed berries',
      ],
      steps: [
        'Whisk the dry ingredients together in a large bowl.',
        'Beat in the egg and milk until just combined.',
        'Cook ladlefuls on a buttered pan until bubbles form, then flip.',
        'Top with warm berries and a drizzle of syrup.',
      ],
    ),
    Recipe(
      id: 'chickpea-curry',
      title: 'Coconut Chickpea Curry',
      emoji: '🍛',
      category: 'Dinner',
      minutes: 35,
      servings: 4,
      summary: 'A cozy one-pot curry with coconut milk and warm spices.',
      ingredients: [
        '1 onion, diced',
        '2 tbsp curry powder',
        '400 g canned chickpeas',
        '400 ml coconut milk',
        '200 g spinach',
        'Steamed rice, to serve',
      ],
      steps: [
        'Soften the onion in a deep pan over medium heat.',
        'Stir in the curry powder and cook for a minute until fragrant.',
        'Add chickpeas and coconut milk, then simmer for 20 minutes.',
        'Fold in the spinach and serve over rice.',
      ],
    ),
    Recipe(
      id: 'avocado-toast',
      title: 'Smashed Avocado Toast',
      emoji: '🥑',
      category: 'Lunch',
      minutes: 10,
      servings: 1,
      summary: 'Creamy avocado on charred sourdough with a citrus kick.',
      ingredients: [
        '2 slices sourdough',
        '1 ripe avocado',
        'Squeeze of lime',
        'Chili flakes',
        'Flaky salt',
      ],
      steps: [
        'Toast the sourdough until deeply golden.',
        'Smash the avocado with lime juice and a pinch of salt.',
        'Spread over the toast and finish with chili flakes.',
      ],
    ),
    Recipe(
      id: 'choc-mug',
      title: 'Chocolate Mug Cake',
      emoji: '🍫',
      category: 'Dessert',
      minutes: 5,
      servings: 1,
      summary: 'Single-serve chocolate cake ready in under five minutes.',
      ingredients: [
        '4 tbsp flour',
        '2 tbsp cocoa powder',
        '3 tbsp sugar',
        '3 tbsp milk',
        '2 tbsp oil',
        'Pinch of salt',
      ],
      steps: [
        'Mix all ingredients in a microwave-safe mug.',
        'Microwave on high for 60-90 seconds until risen.',
        'Let cool for a minute before digging in.',
      ],
      favorite: true,
    ),
    Recipe(
      id: 'tomato-soup',
      title: 'Roasted Tomato Soup',
      emoji: '🍅',
      category: 'Lunch',
      minutes: 45,
      servings: 4,
      summary: 'Slow-roasted tomatoes blended into a silky, smoky soup.',
      ingredients: [
        '1 kg tomatoes, halved',
        '1 onion, quartered',
        '3 garlic cloves',
        '2 tbsp olive oil',
        '500 ml vegetable stock',
        'Basil leaves',
      ],
      steps: [
        'Roast the tomatoes, onion, and garlic with oil for 30 minutes.',
        'Blend the roasted vegetables with the stock until smooth.',
        'Simmer for 10 minutes, then season and finish with basil.',
      ],
    ),
  ];
}
