import 'package:flutter/material.dart';

import 'recipe.dart';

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
            appBar: AppBar(),
            body: const Center(child: Text('Recipe not found')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: [
              IconButton(
                tooltip:
                    recipe.isFavorite ? 'Remove from favorites' : 'Add to favorites',
                icon: Icon(
                  recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                ),
                onPressed: () => box.toggleFavorite(recipe.id),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Text(
                  recipe.emoji,
                  style: const TextStyle(fontSize: 72),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  recipe.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              if (recipe.isFavorite)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Chip(
                      avatar: Icon(
                        Icons.favorite,
                        color: Theme.of(context).colorScheme.primary,
                        size: 16,
                      ),
                      label: const Text('Favorite'),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                recipe.description,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _SectionHeader(title: 'Ingredients'),
              const SizedBox(height: 8),
              if (recipe.ingredients.isEmpty)
                const Text('No ingredients listed yet.')
              else
                ...recipe.ingredients.map(
                  (ingredient) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• '),
                        Expanded(child: Text(ingredient)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              _SectionHeader(title: 'Steps'),
              const SizedBox(height: 8),
              if (recipe.steps.isEmpty)
                const Text('No steps listed yet.')
              else
                ...List.generate(recipe.steps.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text(
                            '${index + 1}.',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Expanded(child: Text(recipe.steps[index])),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
    );
  }
}
