import 'package:flutter/material.dart';

import '../state/recipe_box.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.box, required this.recipeId});

  final RecipeBox box;
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: box,
      builder: (context, _) {
        final recipe = box.recipeById(recipeId);
        if (recipe == null) {
          return const Scaffold(body: Center(child: Text('Recipe removed.')));
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: [
              IconButton(
                icon: Icon(
                  recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                ),
                tooltip: recipe.isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                onPressed: () => box.toggleFavorite(recipe.id),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete recipe',
                onPressed: () {
                  Navigator.of(context).pop();
                  box.remove(recipe.id);
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Hero(
                  tag: 'recipe-emoji-${recipe.id}',
                  child: Text(
                    recipe.emoji,
                    style: const TextStyle(fontSize: 72),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                recipe.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
              for (final ingredient in recipe.ingredients)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text(ingredient),
                ),
              const SizedBox(height: 12),
              Text('Steps', style: Theme.of(context).textTheme.titleLarge),
              for (final (index, step) in recipe.steps.indexed)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    child: Text('${index + 1}'),
                  ),
                  title: Text(step),
                ),
            ],
          ),
        );
      },
    );
  }
}
