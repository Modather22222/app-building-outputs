import 'package:flutter/material.dart';

enum RecipeCategory { breakfast, lunch, dinner, dessert }

extension RecipeCategoryInfo on RecipeCategory {
  String get label => switch (this) {
    RecipeCategory.breakfast => 'Breakfast',
    RecipeCategory.lunch => 'Lunch',
    RecipeCategory.dinner => 'Dinner',
    RecipeCategory.dessert => 'Dessert',
  };

  String get emoji => switch (this) {
    RecipeCategory.breakfast => '🌅',
    RecipeCategory.lunch => '🥗',
    RecipeCategory.dinner => '🍽️',
    RecipeCategory.dessert => '🍰',
  };

  Color get accent => switch (this) {
    RecipeCategory.breakfast => const Color(0xFFE39A2D),
    RecipeCategory.lunch => const Color(0xFF5F9E60),
    RecipeCategory.dinner => const Color(0xFFD0603D),
    RecipeCategory.dessert => const Color(0xFFB05C8A),
  };
}

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.summary,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String name;
  final String summary;
  final String emoji;
  final RecipeCategory category;
  final int minutes;
  final int servings;
  final String difficulty;
  final List<String> ingredients;
  final List<String> steps;
}
