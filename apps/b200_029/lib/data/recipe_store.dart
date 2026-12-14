import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = List<Recipe>.of(_seedRecipes);

  final List<Recipe> _recipes;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  List<String> get categories {
    final values = _recipes.map((recipe) => recipe.category).toSet().toList();
    values.sort();
    return values;
  }

  Recipe? findById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void toggleFavorite(String id) {
    final recipe = findById(id);
    if (recipe == null) {
      return;
    }
    recipe.isFavorite = !recipe.isFavorite;
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }
}

final List<Recipe> _seedRecipes = <Recipe>[
  Recipe(
    id: 'lemon-herb-pasta',
    name: 'Lemon Herb Pasta',
    emoji: '🍝',
    description:
        'A bright, garlicky pasta tossed with lemon, basil and a snowfall of parmesan. Weeknight fast, Sunday good.',
    category: 'Mains',
    prepMinutes: 10,
    cookMinutes: 15,
    servings: 2,
    isFavorite: true,
    ingredients: <String>[
      '250 g spaghetti',
      '2 lemons (zest and juice)',
      '2 tbsp olive oil',
      '1 clove garlic, minced',
      '30 g parmesan, finely grated',
      'A handful of fresh basil',
      'Salt and black pepper',
    ],
    steps: <String>[
      'Boil the spaghetti in well salted water until al dente. Reserve a cup of pasta water before draining.',
      'Warm the olive oil in a pan and gently cook the garlic for 30 seconds, until fragrant but not browned.',
      'Add the lemon zest and juice, then toss in the spaghetti with a splash of pasta water to loosen.',
      'Fold through the parmesan and basil, season to taste, and serve immediately.',
    ],
  ),
  Recipe(
    id: 'blueberry-pancakes',
    name: 'Fluffy Blueberry Pancakes',
    emoji: '🥞',
    description:
        'Tall, tender pancakes studded with blueberries. The batter comes together in one bowl before the coffee finishes brewing.',
    category: 'Breakfast',
    prepMinutes: 10,
    cookMinutes: 15,
    servings: 3,
    ingredients: <String>[
      '200 g plain flour',
      '2 tsp baking powder',
      '2 tbsp sugar',
      '250 ml milk',
      '1 large egg',
      '2 tbsp melted butter',
      '150 g blueberries',
    ],
    steps: <String>[
      'Whisk the flour, baking powder and sugar together in a large bowl.',
      'Beat in the milk, egg and melted butter until just combined; small lumps are fine.',
      'Fold in the blueberries, then rest the batter for five minutes.',
      'Cook ladlefuls on a buttered pan over medium heat until bubbles form, flip, and cook until golden.',
    ],
  ),
  Recipe(
    id: 'roasted-tomato-soup',
    name: 'Roasted Tomato Soup',
    emoji: '🍅',
    description:
        'Slow-roasted tomatoes and garlic blended into a silky, comforting soup. Perfect with a grilled cheese on the side.',
    category: 'Lunch',
    prepMinutes: 10,
    cookMinutes: 35,
    servings: 4,
    isFavorite: true,
    ingredients: <String>[
      '1 kg ripe tomatoes, halved',
      '1 onion, quartered',
      '4 cloves garlic, unpeeled',
      '3 tbsp olive oil',
      '500 ml vegetable stock',
      '1 tbsp balsamic vinegar',
      'Salt, pepper and fresh thyme',
    ],
    steps: <String>[
      'Heat the oven to 200 °C. Toss the tomatoes, onion and garlic with olive oil, salt and pepper on a tray.',
      'Roast for 30 minutes until the edges are charred and the tomatoes are collapsing.',
      'Squeeze the garlic from its skins and tip everything into a pot with the stock and vinegar.',
      'Simmer for five minutes, blend until smooth, and adjust the seasoning. Finish with thyme.',
    ],
  ),
  Recipe(
    id: 'garlic-butter-shrimp',
    name: 'Garlic Butter Shrimp',
    emoji: '🍤',
    description:
        'Sizzling shrimp in a glossy garlic butter sauce with a squeeze of lemon. Ready in less time than it takes to set the table.',
    category: 'Mains',
    prepMinutes: 10,
    cookMinutes: 8,
    servings: 2,
    ingredients: <String>[
      '400 g large shrimp, peeled',
      '3 tbsp butter',
      '3 cloves garlic, sliced',
      'Pinch of chilli flakes',
      '1 lemon, juiced',
      '2 tbsp chopped parsley',
    ],
    steps: <String>[
      'Pat the shrimp dry and season lightly with salt.',
      'Melt half the butter in a wide pan and cook the shrimp for two minutes per side. Remove to a plate.',
      'Add the remaining butter, garlic and chilli flakes and cook gently for one minute.',
      'Return the shrimp, add the lemon juice and parsley, and toss until coated.',
    ],
  ),
  Recipe(
    id: 'chocolate-chip-cookies',
    name: 'Chocolate Chip Cookies',
    emoji: '🍪',
    description:
        'Chewy centres, crisp edges and pools of dark chocolate. The dough can be chilled overnight for an even deeper flavour.',
    category: 'Baking',
    prepMinutes: 20,
    cookMinutes: 12,
    servings: 12,
    ingredients: <String>[
      '150 g soft butter',
      '120 g brown sugar',
      '80 g caster sugar',
      '1 egg',
      '1 tsp vanilla extract',
      '220 g plain flour',
      '1/2 tsp baking soda',
      '200 g dark chocolate, chopped',
    ],
    steps: <String>[
      'Cream the butter and sugars until pale and fluffy, then beat in the egg and vanilla.',
      'Fold in the flour, baking soda and a pinch of salt, followed by the chocolate.',
      'Scoop onto lined trays and chill for at least 30 minutes.',
      'Bake at 180 °C for 10–12 minutes until the edges are set but the middles still look soft. Cool on the tray.',
    ],
  ),
  Recipe(
    id: 'avocado-toast',
    name: 'Smashed Avocado Toast',
    emoji: '🥑',
    description:
        'Toasted sourdough piled with lime-spiked avocado, flaky salt and a little chilli. A five-minute breakfast worth waking up for.',
    category: 'Breakfast',
    prepMinutes: 5,
    cookMinutes: 0,
    servings: 1,
    ingredients: <String>[
      '2 slices sourdough',
      '1 ripe avocado',
      'Juice of half a lime',
      'Pinch of chilli flakes',
      'Flaky sea salt',
      'Extra virgin olive oil',
    ],
    steps: <String>[
      'Toast the sourdough until deeply golden.',
      'Mash the avocado with lime juice and a pinch of salt, leaving it a little chunky.',
      'Spread over the toast and finish with chilli flakes, flaky salt and a drizzle of olive oil.',
    ],
  ),
  Recipe(
    id: 'mango-smoothie',
    name: 'Sunrise Mango Smoothie',
    emoji: '🥭',
    description:
        'A thick, tropical smoothie with mango, banana and yogurt. Add ice for a frostier blend on hot afternoons.',
    category: 'Drinks',
    prepMinutes: 5,
    cookMinutes: 0,
    servings: 2,
    ingredients: <String>[
      '1 large ripe mango, cubed',
      '1 frozen banana',
      '150 g plain yogurt',
      '200 ml orange juice',
      '1 tsp honey (optional)',
      'A handful of ice',
    ],
    steps: <String>[
      'Add all of the ingredients to a blender.',
      'Blend on high for 45–60 seconds until completely smooth.',
      'Taste and add honey if needed, then pour into glasses and serve straight away.',
    ],
  ),
];
