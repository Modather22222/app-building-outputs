import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.steps,
    required this.prepMinutes,
    required this.servings,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final int prepMinutes;
  final int servings;
  final bool isFavorite;

  Recipe copyWith({bool? isFavorite}) {
    return Recipe(
      id: id,
      title: title,
      description: description,
      ingredients: ingredients,
      steps: steps,
      prepMinutes: prepMinutes,
      servings: servings,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
