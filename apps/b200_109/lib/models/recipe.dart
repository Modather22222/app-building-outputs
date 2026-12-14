import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.summary,
    required this.ingredients,
    required this.steps,
    this.favorite = false,
    this.color,
  });

  final String id;
  final String title;
  final String emoji;
  final String category;
  final int minutes;
  final int servings;
  final String summary;
  final List<String> ingredients;
  final List<String> steps;
  final bool favorite;
  final int? color;

  Recipe copyWith({bool? favorite}) {
    return Recipe(
      id: id,
      title: title,
      emoji: emoji,
      category: category,
      minutes: minutes,
      servings: servings,
      summary: summary,
      ingredients: ingredients,
      steps: steps,
      favorite: favorite ?? this.favorite,
      color: color,
    );
  }
}
