import 'package:flutter/foundation.dart';

import 'models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() {
    _seed();
  }

  final List<Recipe> _recipes = <Recipe>[];

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  Recipe? byId(String id) {
    for (final Recipe recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void toggleFavorite(String id) {
    final int index =
        _recipes.indexWhere((Recipe recipe) => recipe.id == id);
    if (index == -1) {
      return;
    }
    _recipes[index] = _recipes[index].copyWith(
      isFavorite: !_recipes[index].isFavorite,
    );
    notifyListeners();
  }

  void add(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void _seed() {
    const List<Recipe> seed = <Recipe>[
      Recipe(
        id: 'r1',
        title: 'Garlic Butter Pasta',
        emoji: '🍝',
        description: 'A silky 20-minute pasta for busy evenings.',
        ingredients: <String>[
          '200 g spaghetti',
          '3 cloves garlic, sliced',
          '2 tbsp butter',
          '1 tbsp olive oil',
          'Grated parmesan',
          'Black pepper',
        ],
        steps: <String>[
          'Boil the spaghetti in salted water until al dente.',
          'Melt butter with olive oil and gently cook the garlic.',
          'Toss pasta in the garlic butter with a splash of pasta water.',
          'Finish with parmesan and plenty of black pepper.',
        ],
        minutes: 20,
      ),
      Recipe(
        id: 'r2',
        title: 'Summer Garden Salad',
        emoji: '🥗',
        description: 'Crisp, fresh and ready in ten minutes.',
        ingredients: <String>[
          '1 cucumber',
          '2 tomatoes',
          'Handful of basil',
          'Olive oil',
          'Lemon juice',
          'Feta cheese',
        ],
        steps: <String>[
          'Chop the cucumber and tomatoes into bite-size pieces.',
          'Tear the basil and crumble the feta on top.',
          'Dress with olive oil and lemon juice, then toss.',
        ],
        minutes: 10,
      ),
      Recipe(
        id: 'r3',
        title: 'Hearty Bean Stew',
        emoji: '🍲',
        description: 'A warming one-pot stew for cold days.',
        ingredients: <String>[
          '2 cans white beans',
          '1 onion, diced',
          '2 carrots, sliced',
          '2 stalks celery',
          '1 tsp smoked paprika',
          'Vegetable stock',
        ],
        steps: <String>[
          'Soften onion, carrots and celery in a large pot.',
          'Add paprika, beans and stock, then simmer 30 minutes.',
          'Mash some beans to thicken and season to taste.',
        ],
        minutes: 40,
      ),
    ];
    _recipes.addAll(seed);
  }
}
