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
        final recipe = box.byId(recipeId);
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Recipe')),
            body: const Center(child: Text('This recipe is no longer available.')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: [
              IconButton(
                icon: Icon(recipe.isFavorite ? Icons.favorite : Icons.favorite_border),
                tooltip: recipe.isFavorite ? 'Remove from favorites' : 'Add to favorites',
                onPressed: () => box.toggleFavorite(recipe.id),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.schedule, size: 18),
                    label: Text('${recipe.prepMinutes} min'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.group, size: 18),
                    label: Text('${recipe.servings} servings'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.format_list_bulleted, size: 18),
                    label: Text('${recipe.ingredients.length} ingredients'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(recipe.description, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 24),
              Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final ingredient in recipe.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline,
                          size: 18, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(ingredient)),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              Text('Steps', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              for (var i = 0; i < recipe.steps.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        child: Text('${i + 1}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(recipe.steps[i])),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
