class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.tags = const <String>[],
    this.favorite = false,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final List<String> tags;
  final bool favorite;

  Recipe copyWith({
    String? title,
    String? description,
    String? emoji,
    int? minutes,
    int? servings,
    List<String>? ingredients,
    List<String>? steps,
    List<String>? tags,
    bool? favorite,
  }) {
    return Recipe(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      emoji: emoji ?? this.emoji,
      minutes: minutes ?? this.minutes,
      servings: servings ?? this.servings,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      tags: tags ?? this.tags,
      favorite: favorite ?? this.favorite,
    );
  }

  bool matches(String query) {
    if (query.trim().isEmpty) return true;
    final String q = query.toLowerCase();
    return title.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q) ||
        tags.any((String tag) => tag.toLowerCase().contains(q));
  }
}
