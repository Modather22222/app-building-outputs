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
          return const Scaffold(
            body: Center(child: Text('Recipe not found')),
          );
        }
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: [
              IconButton(
                tooltip: recipe.isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                onPressed: () => box.toggleFavorite(recipe.id),
                icon: Icon(
                  recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Text(recipe.emoji, style: const TextStyle(fontSize: 72)),
              ),
              const SizedBox(height: 12),
              Text(
                recipe.tagline,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Center(
                child: Wrap(
                  spacing: 8,
                  children: [
                    _MetaChip(icon: Icons.schedule, label: '${recipe.minutes} min'),
                    _MetaChip(icon: Icons.people, label: '${recipe.servings} servings'),
                    _MetaChip(icon: Icons.list, label: '${recipe.ingredients.length} ingredients'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Ingredients', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (final ingredient in recipe.ingredients)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.circle, size: 8),
                        title: Text(ingredient),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Steps', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < recipe.steps.length; i++)
                      ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          child: Text('${i + 1}'),
                        ),
                        title: Text(recipe.steps[i]),
                      ),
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

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
