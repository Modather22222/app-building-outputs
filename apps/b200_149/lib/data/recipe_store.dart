import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore({List<Recipe>? recipes})
      : _recipes = List<Recipe>.of(recipes ?? seedRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  String _query = '';
  String? _category;
  bool _favoritesOnly = false;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  String get query => _query;

  String? get category => _category;

  bool get favoritesOnly => _favoritesOnly;

  int get favoriteCount => _favoriteIds.length;

  List<String> get categories {
    final values = _recipes.map((recipe) => recipe.category).toSet().toList()
      ..sort();
    return values;
  }

  List<Recipe> get visibleRecipes {
    final normalizedQuery = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      if (_favoritesOnly && !_favoriteIds.contains(recipe.id)) {
        return false;
      }
      if (_category != null && recipe.category != _category) {
        return false;
      }
      if (normalizedQuery.isEmpty) {
        return true;
      }
      return recipe.title.toLowerCase().contains(normalizedQuery) ||
          recipe.description.toLowerCase().contains(normalizedQuery) ||
          recipe.category.toLowerCase().contains(normalizedQuery) ||
          recipe.ingredients
              .any((item) => item.toLowerCase().contains(normalizedQuery));
    }).toList();
  }

  Recipe? recipeById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void setCategory(String? value) {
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

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _category = null;
    _favoritesOnly = false;
    notifyListeners();
  }
}

const List<Recipe> seedRecipes = <Recipe>[
  Recipe(
    id: 'creamy-tomato-pasta',
    title: 'Creamy Tomato Pasta',
    description:
        'Silky tomato sauce with garlic, basil, and a swirl of cream.',
    category: 'Dinner',
    emoji: '🍝',
    servings: 2,
    minutes: 25,
    ingredients: <String>[
      '250 g spaghetti',
      '2 tbsp olive oil',
      '3 garlic cloves, sliced',
      '400 g crushed tomatoes',
      '100 ml heavy cream',
      'A handful of fresh basil',
      'Parmesan, salt, and pepper',
    ],
    steps: <String>[
      'Boil the spaghetti in salted water until just tender.',
      'Warm the olive oil and gently fry the garlic until fragrant.',
      'Add the tomatoes and simmer for ten minutes.',
      'Stir in the cream, then toss with the drained pasta.',
      'Finish with basil, parmesan, salt, and pepper.',
    ],
  ),
  Recipe(
    id: 'lemon-blueberry-pancakes',
    title: 'Lemon Blueberry Pancakes',
    description: 'Fluffy weekend pancakes brightened with lemon zest.',
    category: 'Breakfast',
    emoji: '🥞',
    servings: 4,
    minutes: 30,
    ingredients: <String>[
      '200 g all-purpose flour',
      '2 tbsp sugar',
      '2 tsp baking powder',
      '1 egg',
      '250 ml milk',
      'Zest of 1 lemon',
      '150 g blueberries',
      'Butter for the pan',
    ],
    steps: <String>[
      'Whisk the flour, sugar, and baking powder together.',
      'Beat in the egg, milk, and lemon zest until smooth.',
      'Fold the blueberries into the batter gently.',
      'Cook ladlefuls on a buttered pan until bubbles appear.',
      'Flip and cook until golden, then serve warm.',
    ],
  ),
  Recipe(
    id: 'rainbow-veggie-bowl',
    title: 'Rainbow Veggie Bowl',
    description: 'Crunchy greens, roasted veg, and a bright tahini drizzle.',
    category: 'Lunch',
    emoji: '🥗',
    servings: 2,
    minutes: 20,
    ingredients: <String>[
      '1 cup cooked quinoa',
      '1 carrot, grated',
      '1 cup shredded red cabbage',
      '1 avocado, sliced',
      'A handful of cherry tomatoes',
      '2 tbsp tahini',
      'Juice of 1 lemon',
      'Salt and chili flakes',
    ],
    steps: <String>[
      'Divide the warm quinoa between two bowls.',
      'Arrange the vegetables in colorful sections on top.',
      'Whisk the tahini with lemon juice and a splash of water.',
      'Drizzle the dressing over the bowls.',
      'Season with salt and chili flakes before serving.',
    ],
  ),
  Recipe(
    id: 'garlic-butter-shrimp',
    title: 'Garlic Butter Shrimp',
    description: 'Sizzling shrimp in a lemon-garlic butter sauce.',
    category: 'Dinner',
    emoji: '🍤',
    servings: 3,
    minutes: 15,
    ingredients: <String>[
      '500 g shrimp, peeled',
      '3 tbsp butter',
      '4 garlic cloves, minced',
      'Juice of 1 lemon',
      '1 tsp smoked paprika',
      'Fresh parsley',
      'Salt and pepper',
    ],
    steps: <String>[
      'Pat the shrimp dry and season with salt and paprika.',
      'Melt the butter in a wide pan over medium-high heat.',
      'Add the garlic and cook for thirty seconds.',
      'Add the shrimp and cook until pink, about two minutes per side.',
      'Squeeze over the lemon and scatter with parsley.',
    ],
  ),
  Recipe(
    id: 'chocolate-mug-cake',
    title: 'Chocolate Mug Cake',
    description: 'A single-serving chocolate cake ready in five minutes.',
    category: 'Dessert',
    emoji: '🍫',
    servings: 1,
    minutes: 5,
    ingredients: <String>[
      '4 tbsp flour',
      '2 tbsp cocoa powder',
      '3 tbsp sugar',
      '3 tbsp milk',
      '2 tbsp melted butter',
      'A pinch of salt',
      'Chocolate chips',
    ],
    steps: <String>[
      'Whisk the dry ingredients together in a mug.',
      'Stir in the milk and melted butter until smooth.',
      'Drop in a few chocolate chips.',
      'Microwave for about seventy seconds.',
      'Let it rest for a minute before digging in.',
    ],
  ),
  Recipe(
    id: 'crispy-chickpea-snack',
    title: 'Crispy Chickpea Snack',
    description: 'Spiced roasted chickpeas for a crunchy afternoon bite.',
    category: 'Snack',
    emoji: '🥨',
    servings: 4,
    minutes: 35,
    ingredients: <String>[
      '2 cans chickpeas, drained',
      '2 tbsp olive oil',
      '1 tsp cumin',
      '1 tsp paprika',
      '1/2 tsp garlic powder',
      'Salt to taste',
    ],
    steps: <String>[
      'Heat the oven to 200°C and pat the chickpeas very dry.',
      'Toss them with olive oil and the spices.',
      'Spread on a tray in a single layer.',
      'Roast for twenty-five to thirty minutes, shaking halfway.',
      'Cool slightly and season with more salt if needed.',
    ],
  ),
];
