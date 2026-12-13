import 'package:flutter/material.dart';

import '../state/recipe_box.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatelessWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: box,
      builder: (context, _) {
        final recipes = box.recipes;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Recipe Box'),
            actions: [
              IconButton(
                tooltip: box.showFavoritesOnly
                    ? 'Showing favorites only'
                    : 'Show favorites only',
                onPressed: box.toggleFavoritesOnly,
                icon: Icon(
                  box.showFavoritesOnly ? Icons.favorite : Icons.favorite_border,
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  onChanged: box.search,
                  decoration: InputDecoration(
                    hintText: 'Search recipes',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: box.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () => box.search(''),
                            icon: const Icon(Icons.clear),
                          ),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${recipes.length} of ${box.totalCount} recipes · '
                    '${box.favoriteCount} favorited',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? const _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: recipes.length,
                        itemBuilder: (context, index) {
                          final recipe = recipes[index];
                          return Card(
                            child: ListTile(
                              leading: Text(
                                recipe.emoji,
                                style: const TextStyle(fontSize: 28),
                              ),
                              title: Text(recipe.title),
                              subtitle: Text(
                                '${recipe.tagline} · ${recipe.minutes} min',
                              ),
                              trailing: Icon(
                                recipe.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: recipe.isFavorite
                                    ? Theme.of(context).colorScheme.error
                                    : null,
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => RecipeDetailScreen(
                                      box: box,
                                      recipeId: recipe.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.no_meals, size: 48),
          SizedBox(height: 12),
          Text('No recipes match. Try a different search.'),
        ],
      ),
    );
  }
}
