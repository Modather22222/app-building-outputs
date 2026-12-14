import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? initial}) : _recipes = <Recipe>[...?initial];

  final List<Recipe> _recipes;
  String _query = '';
  int _nextId = 100;

  String get query => _query;

  List<Recipe> get all => List<Recipe>.unmodifiable(_recipes);

  List<Recipe> get recipes {
    final List<Recipe> filtered =
        _recipes.where((Recipe r) => r.matches(_query)).toList();
    filtered.sort((Recipe a, Recipe b) {
      if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
    return filtered;
  }

  int get favoriteCount =>
      _recipes.where((Recipe r) => r.favorite).length;

  Recipe? byId(String id) {
    for (final Recipe recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void search(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final int index = _recipes.indexWhere((Recipe r) => r.id == id);
    if (index == -1) return;
    _recipes[index] = _recipes[index].copyWith(
      favorite: !_recipes[index].favorite,
    );
    notifyListeners();
  }

  void addRecipe({
    required String title,
    required String description,
    required String emoji,
    required int minutes,
    required int servings,
    required List<String> ingredients,
    required List<String> steps,
    List<String> tags = const <String>[],
  }) {
    _recipes.insert(
      0,
      Recipe(
        id: 'local-${_nextId++}',
        title: title,
        description: description,
        emoji: emoji,
        minutes: minutes,
        servings: servings,
        ingredients: ingredients,
        steps: steps,
        tags: tags,
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    _recipes.removeWhere((Recipe r) => r.id == id);
    notifyListeners();
  }
}

RecipeBox buildSeedRecipeBox() {
  return RecipeBox(
    initial: const <Recipe>[
      Recipe(
        id: 'r1',
        title: 'Lemon Garlic Pasta',
        description:
            'A bright, fifteen-minute pasta tossed with lemon, garlic and parmesan.',
        emoji: '🍝',
        minutes: 15,
        servings: 2,
        tags: <String>['pasta', 'quick', 'vegetarian'],
        ingredients: <String>[
          '200 g spaghetti',
          '3 cloves garlic, sliced',
          '1 lemon, zest and juice',
          '40 g parmesan, grated',
          '3 tbsp olive oil',
          'Handful of parsley',
        ],
        steps: <String>[
          'Boil the spaghetti in salted water until al dente.',
          'Warm the olive oil and gently fry the garlic until golden.',
          'Toss the pasta with garlic oil, lemon zest and juice.',
          'Fold in parmesan and parsley, then serve immediately.',
        ],
      ),
      Recipe(
        id: 'r2',
        title: 'Fluffy Banana Pancakes',
        description:
            'Weekend pancakes made extra light with mashed ripe banana and buttermilk.',
        emoji: '🥞',
        minutes: 25,
        servings: 4,
        tags: <String>['breakfast', 'sweet'],
        ingredients: <String>[
          '2 ripe bananas, mashed',
          '2 eggs',
          '200 ml buttermilk',
          '150 g flour',
          '1 tsp baking powder',
          'Pinch of salt',
        ],
        steps: <String>[
          'Whisk the banana, eggs and buttermilk together.',
          'Fold in the flour, baking powder and salt until just combined.',
          'Rest the batter for ten minutes.',
          'Cook spoonfuls on a hot buttered pan until bubbles form, then flip.',
        ],
      ),
      Recipe(
        id: 'r3',
        title: 'Roasted Tomato Soup',
        description:
            'Slow-roasted tomatoes blended into a silky, warming soup with basil.',
        emoji: '🍅',
        minutes: 50,
        servings: 4,
        favorite: true,
        tags: <String>['soup', 'comfort'],
        ingredients: <String>[
          '1 kg ripe tomatoes, halved',
          '1 onion, quartered',
          '4 cloves garlic',
          '2 tbsp olive oil',
          '500 ml vegetable stock',
          'Fresh basil leaves',
        ],
        steps: <String>[
          'Roast the tomatoes, onion and garlic with oil for 35 minutes.',
          'Transfer to a pot and add the stock.',
          'Simmer for 10 minutes, then blend until smooth.',
          'Season to taste and finish with torn basil.',
        ],
      ),
      Recipe(
        id: 'r4',
        title: 'Chickpea Curry',
        description:
            'A creamy coconut and tomato curry with chickpeas and spinach.',
        emoji: '🍛',
        minutes: 35,
        servings: 3,
        favorite: true,
        tags: <String>['curry', 'vegan', 'dinner'],
        ingredients: <String>[
          '1 can chickpeas, drained',
          '400 ml coconut milk',
          '1 can chopped tomatoes',
          '1 onion, diced',
          '2 tbsp curry powder',
          'Handful of spinach',
        ],
        steps: <String>[
          'Soften the onion in a little oil.',
          'Stir in the curry powder and cook for one minute.',
          'Add tomatoes, coconut milk and chickpeas.',
          'Simmer for 20 minutes, then wilt in the spinach.',
        ],
      ),
      Recipe(
        id: 'r5',
        title: 'Berry Yogurt Bowl',
        description:
            'A fast breakfast bowl layered with yogurt, oats, berries and honey.',
        emoji: '🫐',
        minutes: 5,
        servings: 1,
        tags: <String>['breakfast', 'no-cook', 'healthy'],
        ingredients: <String>[
          '200 g Greek yogurt',
          '40 g rolled oats',
          '100 g mixed berries',
          '1 tbsp honey',
          'Splash of milk',
        ],
        steps: <String>[
          'Spoon the yogurt into a bowl.',
          'Top with oats and berries.',
          'Drizzle with honey and add a splash of milk.',
        ],
      ),
    ],
  );
}
