class Recipe {
  Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final int id;
  final String title;
  final String emoji;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  bool isFavorite;
}
