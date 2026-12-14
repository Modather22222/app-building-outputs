class Recipe {
  Recipe({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.category,
    required this.prepMinutes,
    required this.cookMinutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final String emoji;
  final String description;
  final String category;
  final int prepMinutes;
  final int cookMinutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  bool isFavorite;

  int get totalMinutes => prepMinutes + cookMinutes;
}
