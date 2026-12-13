import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe> seed = const []}) : _recipes = List<Recipe>.of(seed);

  final List<Recipe> _recipes;

  static const List<Recipe> sampleRecipes = [
    Recipe(
      id: 'r1',
      title: 'Midnight Chili',
      emoji: '🌶️',
      description: 'A smoky, slow-simmered chili for cold evenings.',
      ingredients: [
        '500 g ground beef',
        '2 cans crushed tomatoes',
        '1 can kidney beans',
        '1 onion, diced',
        '2 tbsp chili powder',
        '1 tsp smoked paprika',
      ],
      steps: [
        'Brown the beef with the onion in a large pot.',
        'Stir in the spices and toast for one minute.',
        'Add tomatoes and beans, then simmer for 45 minutes.',
        'Season with salt and serve hot.',
      ],
      minutes: 60,
      servings: 4,
      isFavorite: true,
    ),
    Recipe(
      id: 'r2',
      title: 'Lemon Herb Pasta',
      emoji: '🍋',
      description: 'A bright weeknight pasta that comes together in one pan.',
      ingredients: [
        '250 g spaghetti',
        '1 lemon, zested and juiced',
        '3 tbsp olive oil',
        '2 cloves garlic, sliced',
        '40 g grated parmesan',
        'A handful of fresh basil',
      ],
      steps: [
        'Cook the spaghetti in salted water until al dente.',
        'Warm the oil with the garlic until fragrant.',
        'Toss the pasta with lemon juice, zest, and parmesan.',
        'Finish with basil and a splash of pasta water.',
      ],
      minutes: 25,
      servings: 2,
    ),
    Recipe(
      id: 'r3',
      title: 'Blueberry Pancakes',
      emoji: '🥞',
      description: 'Fluffy weekend pancakes bursting with berries.',
      ingredients: [
        '200 g flour',
        '2 tsp baking powder',
        '1 tbsp sugar',
        '300 ml milk',
        '2 eggs',
        '150 g blueberries',
        'Knob of butter for the pan',
      ],
      steps: [
        'Whisk the dry ingredients, then stir in milk and eggs.',
        'Fold in the blueberries gently.',
        'Cook spoonfuls in butter over medium heat until bubbly.',
        'Flip and cook until golden, then stack and serve.',
      ],
      minutes: 20,
      servings: 3,
      isFavorite: true,
    ),
    Recipe(
      id: 'r4',
      title: 'Garden Goddess Salad',
      emoji: '🥗',
      description: 'A crisp, herby salad that goes with everything.',
      ingredients: [
        '1 cucumber, ribboned',
        '2 ripe tomatoes, wedged',
        'Half a red onion, thinly sliced',
        'A handful of mint and parsley',
        '3 tbsp olive oil',
        '1 tbsp red wine vinegar',
      ],
      steps: [
        'Toss the vegetables and herbs in a wide bowl.',
        'Whisk the oil and vinegar with a pinch of salt.',
        'Dress the salad just before serving.',
      ],
      minutes: 15,
      servings: 2,
    ),
  ];

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  int get favoriteCount => _recipes.where((recipe) => recipe.isFavorite).length;

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void add(Recipe recipe) {
    _recipes.add(recipe);
    notifyListeners();
  }

  void remove(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) {
      return;
    }
    _recipes[index] = _recipes[index].copyWith(
      isFavorite: !_recipes[index].isFavorite,
    );
    notifyListeners();
  }
}
