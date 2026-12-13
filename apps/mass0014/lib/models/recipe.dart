import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.tagline,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String emoji;
  final String tagline;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  Recipe copyWith({bool? isFavorite}) {
    return Recipe(
      id: id,
      title: title,
      emoji: emoji,
      tagline: tagline,
      minutes: minutes,
      servings: servings,
      ingredients: ingredients,
      steps: steps,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

const List<Recipe> seedRecipes = [
  Recipe(
    id: 'pancakes',
    title: 'Blueberry Pancakes',
    emoji: '🥞',
    tagline: 'Fluffy weekend classic',
    minutes: 25,
    servings: 4,
    ingredients: [
      '2 cups flour',
      '2 tbsp sugar',
      '2 tsp baking powder',
      '2 eggs',
      '1 3/4 cups milk',
      '1 cup blueberries',
      'Butter for the pan',
    ],
    steps: [
      'Whisk the dry ingredients in a large bowl.',
      'Beat in eggs and milk until just combined.',
      'Fold in the blueberries gently.',
      'Pour ladlefuls onto a buttered medium-hot pan.',
      'Flip when bubbles form, cook until golden.',
    ],
  ),
  Recipe(
    id: 'carbonara',
    title: 'Spaghetti Carbonara',
    emoji: '🍝',
    tagline: 'Roman comfort food in 30 minutes',
    minutes: 30,
    servings: 2,
    ingredients: [
      '200 g spaghetti',
      '100 g guanciale or bacon',
      '2 egg yolks + 1 whole egg',
      '50 g pecorino cheese',
      'Freshly ground black pepper',
    ],
    steps: [
      'Boil the spaghetti until al dente.',
      'Crisp the guanciale in a cold pan over medium heat.',
      'Whisk eggs with grated pecorino and pepper.',
      'Toss hot pasta with guanciale off the heat.',
      'Stir in the egg mixture; loosen with pasta water.',
    ],
  ),
  Recipe(
    id: 'ramen',
    title: 'Weeknight Shoyu Ramen',
    emoji: '🍜',
    tagline: 'Quick broth, big flavor',
    minutes: 40,
    servings: 2,
    ingredients: [
      '4 cups chicken stock',
      '2 tbsp soy sauce',
      '1 tsp mirin',
      '2 portions ramen noodles',
      '2 soft-boiled eggs',
      'Scallions and nori to finish',
    ],
    steps: [
      'Simmer stock with soy sauce and mirin.',
      'Cook noodles separately, then drain.',
      'Halve the eggs and sear them cut-side down.',
      'Assemble noodles in bowls and pour over broth.',
      'Top with eggs, scallions, and nori.',
    ],
  ),
  Recipe(
    id: 'salad',
    title: 'Greek Village Salad',
    emoji: '🥗',
    tagline: 'No lettuce, all crunch',
    minutes: 15,
    servings: 4,
    ingredients: [
      '4 ripe tomatoes, wedged',
      '1 cucumber, thick slices',
      '1 red onion, thinly sliced',
      '200 g feta cheese',
      'Kalamata olives',
      'Olive oil and dried oregano',
    ],
    steps: [
      'Arrange tomatoes, cucumber, and onion on a platter.',
      'Scatter olives and lay the feta slab on top.',
      'Dress generously with olive oil.',
      'Finish with oregano and a pinch of salt.',
    ],
  ),
  Recipe(
    id: 'curry',
    title: 'Chickpea Coconut Curry',
    emoji: '🍛',
    tagline: 'Pantry-friendly one pot',
    minutes: 35,
    servings: 4,
    ingredients: [
      '2 cans chickpeas, drained',
      '1 can coconut milk',
      '1 onion, diced',
      '3 cloves garlic, minced',
      '2 tbsp curry powder',
      'Spinach to stir through',
      'Rice to serve',
    ],
    steps: [
      'Sweat the onion and garlic until translucent.',
      'Toast the curry powder for one minute.',
      'Add chickpeas and coconut milk; simmer 20 minutes.',
      'Wilt in the spinach just before serving.',
      'Serve over steamed rice.',
    ],
  ),
  Recipe(
    id: 'cookies',
    title: 'Brown Butter Cookies',
    emoji: '🍪',
    tagline: 'Chewy centers, crisp edges',
    minutes: 45,
    servings: 12,
    ingredients: [
      '1 cup butter, browned and cooled',
      '3/4 cup brown sugar',
      '1 egg + 1 yolk',
      '2 cups flour',
      '1 tsp baking soda',
      '1 1/2 cups chocolate chunks',
      'Flaky salt to finish',
    ],
    steps: [
      'Brown the butter and let it cool slightly.',
      'Cream butter with sugar, then beat in eggs.',
      'Fold in flour, baking soda, and chocolate chunks.',
      'Chill the dough for 30 minutes.',
      'Bake at 180°C for 11 minutes and salt while warm.',
    ],
  ),
];
