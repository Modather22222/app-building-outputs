import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
    required this.ingredients,
    required this.steps,
    required this.minutes,
    required this.servings,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String emoji;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final int minutes;
  final int servings;
  final bool isFavorite;

  Recipe copyWith({
    String? title,
    String? emoji,
    String? description,
    List<String>? ingredients,
    List<String>? steps,
    int? minutes,
    int? servings,
    bool? isFavorite,
  }) {
    return Recipe(
      id: id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      minutes: minutes ?? this.minutes,
      servings: servings ?? this.servings,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
