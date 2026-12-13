import 'package:flutter/foundation.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String emoji;
  final String category;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  Recipe copyWith({bool? isFavorite}) => Recipe(
        id: id,
        title: title,
        emoji: emoji,
        category: category,
        minutes: minutes,
        servings: servings,
        ingredients: ingredients,
        steps: steps,
        isFavorite: isFavorite ?? this.isFavorite,
      );
}

class RecipeBox extends ChangeNotifier {
  RecipeBox() : _recipes = _seed();

  final List<Recipe> _recipes;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  Recipe? byId(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    return index == -1 ? null : _recipes[index];
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) return;
    final recipe = _recipes[index];
    _recipes[index] = recipe.copyWith(isFavorite: !recipe.isFavorite);
    notifyListeners();
  }

  static List<Recipe> _seed() => const [
        Recipe(
          id: 'r1',
          title: 'Fluffy Buttermilk Pancakes',
          emoji: '🥞',
          category: 'Breakfast',
          minutes: 25,
          servings: 4,
          ingredients: [
            '2 cups all-purpose flour',
            '2 cups buttermilk',
            '2 large eggs',
            '2 tbsp melted butter',
            '2 tsp baking powder',
            '1 pinch of salt',
          ],
          steps: [
            'Whisk the dry ingredients in a large bowl.',
            'Beat in buttermilk, eggs, and melted butter until just combined.',
            'Rest the batter for 5 minutes while the pan heats on medium.',
            'Pour 1/4 cup rounds and flip when bubbles pop on top.',
            'Serve warm with maple syrup.',
          ],
        ),
        Recipe(
          id: 'r2',
          title: 'Classic Spaghetti Carbonara',
          emoji: '🍝',
          category: 'Dinner',
          minutes: 30,
          servings: 2,
          ingredients: [
            '200 g spaghetti',
            '100 g guanciale, diced',
            '2 egg yolks + 1 whole egg',
            '50 g pecorino romano, grated',
            'Freshly cracked black pepper',
          ],
          steps: [
            'Boil the spaghetti in salted water until al dente.',
            'Crisp the guanciale in a cold pan over medium heat.',
            'Whisk eggs and pecorino with lots of black pepper.',
            'Toss hot pasta with guanciale off the heat, then stir in the egg mix.',
            'Loosen with pasta water and serve immediately.',
          ],
        ),
        Recipe(
          id: 'r3',
          title: 'Lemon Chickpea Salad',
          emoji: '🥗',
          category: 'Lunch',
          minutes: 15,
          servings: 2,
          ingredients: [
            '2 cans chickpeas, drained',
            '1 cucumber, diced',
            'Cherry tomatoes, halved',
            'Juice of 1 lemon',
            '3 tbsp olive oil',
            'Handful of parsley, chopped',
          ],
          steps: [
            'Rinse and drain the chickpeas well.',
            'Chop the cucumber, tomatoes, and parsley.',
            'Whisk lemon juice with olive oil, salt, and pepper.',
            'Toss everything together and rest 5 minutes before serving.',
          ],
        ),
        Recipe(
          id: 'r4',
          title: 'Easy Chicken Tikka Masala',
          emoji: '🍛',
          category: 'Dinner',
          minutes: 45,
          servings: 4,
          ingredients: [
            '600 g chicken thigh, cubed',
            '200 ml tomato passata',
            '200 ml heavy cream',
            '2 tbsp tikka masala paste',
            '1 onion, finely chopped',
            'Fresh coriander to finish',
          ],
          steps: [
            'Sear the chicken in a hot pan, then set aside.',
            'Soften the onion and stir in the masala paste.',
            'Add passata and simmer 10 minutes.',
            'Return the chicken, pour in cream, and simmer 10 more.',
            'Finish with coriander and serve with rice.',
          ],
        ),
        Recipe(
          id: 'r5',
          title: 'Chewy Chocolate Chip Cookies',
          emoji: '🍪',
          category: 'Dessert',
          minutes: 35,
          servings: 24,
          ingredients: [
            '250 g flour',
            '170 g melted butter',
            '150 g brown sugar',
            '1 egg + 1 yolk',
            '200 g chocolate chips',
            '1 tsp vanilla extract',
          ],
          steps: [
            'Whisk melted butter with both sugars until smooth.',
            'Beat in egg, yolk, and vanilla.',
            'Fold in flour, baking soda, and chocolate chips.',
            'Chill the dough 30 minutes, then scoop onto trays.',
            'Bake at 180°C for 11-12 minutes until edges set.',
          ],
        ),
        Recipe(
          id: 'r6',
          title: 'Smashed Avocado Toast',
          emoji: '🥑',
          category: 'Breakfast',
          minutes: 10,
          servings: 1,
          ingredients: [
            '2 slices sourdough bread',
            '1 ripe avocado',
            'Juice of 1/2 lemon',
            'Chili flakes',
            'Flaky salt and olive oil',
          ],
          steps: [
            'Toast the sourdough until deeply golden.',
            'Smash the avocado with lemon juice and salt.',
            'Pile onto the toast and drizzle with olive oil.',
            'Finish with chili flakes and flaky salt.',
          ],
        ),
      ];
}
