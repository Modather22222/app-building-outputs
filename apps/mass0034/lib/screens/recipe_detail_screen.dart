import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.box, required this.id});

  final RecipeBox box;
  final String id;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: box,
      builder: (context, _) {
        final recipe = box.byId(id);
        if (recipe == null) {
          return const Scaffold(
            body: Center(child: Text('This recipe is no longer in the box.')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
            actions: [
              IconButton(
                tooltip: recipe.isFavorite ? 'Remove favorite' : 'Add favorite',
                onPressed: () => box.toggleFavorite(recipe.id),
                icon: Icon(
                  recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: recipe.isFavorite
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
              ),
              IconButton(
                tooltip: 'Delete recipe',
                onPressed: () => _confirmDelete(context, recipe),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              Center(
                child: Hero(
                  tag: 'recipe-emoji-${recipe.id}',
                  child: Material(
                    type: MaterialType.transparency,
                    child: Text(
                      recipe.emoji,
                      style: const TextStyle(fontSize: 72),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                recipe.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.schedule, size: 18),
                  const SizedBox(width: 6),
                  Text('${recipe.minutes} min'),
                  const SizedBox(width: 20),
                  const Icon(Icons.group_outlined, size: 18),
                  const SizedBox(width: 6),
                  Text('Serves ${recipe.servings}'),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                'Ingredients',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (recipe.ingredients.isEmpty)
                const Text('No ingredients listed yet.')
              else
                for (final ingredient in recipe.ingredients)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  '),
                        Expanded(child: Text(ingredient)),
                      ],
                    ),
                  ),
              const SizedBox(height: 28),
              Text('Steps', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (recipe.steps.isEmpty)
                const Text('No steps written down yet.')
              else
                for (var i = 0; i < recipe.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 12),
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

  Future<void> _confirmDelete(BuildContext context, Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete recipe?'),
        content: Text('"${recipe.title}" will be removed from your box.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      if (context.mounted) {
        Navigator.pop(context);
      }
      box.remove(recipe.id);
    }
  }
}
