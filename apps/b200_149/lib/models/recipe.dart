class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.emoji,
    required this.servings,
    required this.minutes,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String emoji;
  final int servings;
  final int minutes;
  final List<String> ingredients;
  final List<String> steps;

  String get durationLabel {
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final remaining = minutes % 60;
    if (remaining == 0) {
      return '$hours hr';
    }
    return '$hours hr $remaining min';
  }
}
