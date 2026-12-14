import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = _seed();

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.remove(id)) {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void removeRecipe(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    _favoriteIds.remove(id);
    notifyListeners();
  }

  static List<Recipe> _seed() {
    return const <Recipe>[
      Recipe(
        id: 'pancakes',
        name: 'Fluffy Pancakes',
        emoji: '🥞',
        category: 'Breakfast',
        minutes: 25,
        servings: 4,
        description:
            'Light, golden pancakes that stack beautifully and soak up plenty of maple syrup.',
        ingredients: <String>[
          '1 1/2 cups all-purpose flour',
          '3 1/2 tsp baking powder',
          '1 tbsp sugar',
          '1/4 tsp salt',
          '1 1/4 cups milk',
          '1 egg',
          '3 tbsp melted butter',
        ],
        steps: <String>[
          'Whisk the flour, baking powder, sugar and salt in a large bowl.',
          'Beat in the milk, egg and melted butter until smooth.',
          'Heat a lightly oiled griddle over medium-high heat.',
          'Pour 1/4 cup batter per pancake and cook until bubbles form.',
          'Flip and cook until golden brown, then serve warm.',
        ],
      ),
      Recipe(
        id: 'pasta',
        name: 'Tomato Basil Pasta',
        emoji: '🍝',
        category: 'Dinner',
        minutes: 30,
        servings: 2,
        description:
            'A weeknight classic: silky tomato sauce, fresh basil and a shower of parmesan.',
        ingredients: <String>[
          '200 g spaghetti',
          '2 tbsp olive oil',
          '2 cloves garlic, minced',
          '400 g crushed tomatoes',
          'A handful of fresh basil',
          'Parmesan, to serve',
        ],
        steps: <String>[
          'Cook the spaghetti in salted boiling water until al dente.',
          'Warm the olive oil and gently fry the garlic until fragrant.',
          'Add the tomatoes and simmer for 10 minutes.',
          'Toss the pasta through the sauce with torn basil.',
          'Finish with grated parmesan and black pepper.',
        ],
      ),
      Recipe(
        id: 'salad',
        name: 'Crispy Garden Salad',
        emoji: '🥗',
        category: 'Lunch',
        minutes: 15,
        servings: 2,
        description:
            'Crunchy greens, cherry tomatoes and a bright lemon dressing for a fresh midday bite.',
        ingredients: <String>[
          '1 head romaine lettuce',
          '1 cup cherry tomatoes, halved',
          '1 cucumber, sliced',
          '1/4 red onion, thinly sliced',
          '2 tbsp olive oil',
          '1 tbsp lemon juice',
        ],
        steps: <String>[
          'Wash and tear the lettuce into bite-sized pieces.',
          'Combine the lettuce, tomatoes, cucumber and onion.',
          'Whisk the olive oil and lemon juice with a pinch of salt.',
          'Drizzle the dressing over the salad and toss gently.',
        ],
      ),
      Recipe(
        id: 'cookies',
        name: 'Chocolate Chip Cookies',
        emoji: '🍪',
        category: 'Dessert',
        minutes: 40,
        servings: 12,
        description:
            'Chewy centers, crisp edges and pools of melted chocolate in every bite.',
        ingredients: <String>[
          '2 1/4 cups flour',
          '1 tsp baking soda',
          '1 cup butter, softened',
          '3/4 cup brown sugar',
          '2 eggs',
          '2 cups chocolate chips',
        ],
        steps: <String>[
          'Preheat the oven to 190°C and line two baking trays.',
          'Cream the butter and sugar until light and fluffy.',
          'Beat in the eggs, then fold in the flour and baking soda.',
          'Stir through the chocolate chips.',
          'Scoop onto trays and bake for 10–12 minutes.',
        ],
      ),
      Recipe(
        id: 'soup',
        name: 'Roasted Pumpkin Soup',
        emoji: '🍲',
        category: 'Dinner',
        minutes: 50,
        servings: 4,
        description:
            'Velvety pumpkin soup with roasted garlic and a swirl of cream to warm you up.',
        ingredients: <String>[
          '1 kg pumpkin, cubed',
          '1 onion, quartered',
          '3 cloves garlic',
          '2 tbsp olive oil',
          '750 ml vegetable stock',
          '100 ml cream',
        ],
        steps: <String>[
          'Heat the oven to 200°C and toss the pumpkin, onion and garlic in oil.',
          'Roast for 30 minutes until tender and caramelised.',
          'Blend the roasted vegetables with the stock until smooth.',
          'Stir in the cream, season and warm through before serving.',
        ],
      ),
      Recipe(
        id: 'smoothie',
        name: 'Berry Breakfast Smoothie',
        emoji: '🫐',
        category: 'Breakfast',
        minutes: 5,
        servings: 1,
        description:
            'A quick, creamy blend of berries, banana and yogurt to start the day right.',
        ingredients: <String>[
          '1 cup frozen mixed berries',
          '1 banana',
          '1/2 cup Greek yogurt',
          '1/2 cup milk',
          '1 tsp honey',
        ],
        steps: <String>[
          'Add all the ingredients to a blender.',
          'Blend on high until smooth and creamy.',
          'Pour into a glass and enjoy immediately.',
        ],
      ),
    ];
  }
}
