import 'package:flutter/material.dart';

import '../recipe_store.dart';
import '../recipe_store_scope.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final RecipeStore store = RecipeStoreScope.of(context);
    final recipe = store.byId(recipeId);

    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Recipe')),
        body: const Center(child: Text('Recipe not found.')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar.large(
            expandedHeight: 180,
            pinned: true,
            title: Text(recipe.title),
            actions: <Widget>[
              IconButton(
                icon: Icon(
                  recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                ),
                onPressed: () => store.toggleFavorite(recipe.id),
                tooltip: 'Favorite',
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Center(
                child: Text(
                  recipe.emoji,
                  style: const TextStyle(fontSize: 72),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                Text(recipe.description,
                    style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 8),
                Chip(
                  avatar: const Icon(Icons.schedule, size: 18),
                  label: Text('${recipe.minutes} minutes'),
                ),
                const SizedBox(height: 16),
                Text('Ingredients',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                for (final String ingredient in recipe.ingredients)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.circle, size: 8),
                    visualDensity: VisualDensity.compact,
                    title: Text(ingredient),
                  ),
                const SizedBox(height: 16),
                Text('Steps',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                for (int i = 0; i < recipe.steps.length; i++)
                  ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    leading: CircleAvatar(
                      radius: 14,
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
  }
}
