import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';
import 'recipe_detail_screen.dart';
import 'recipe_edit_screen.dart';

class RecipeListScreen extends StatelessWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: box,
      builder: (context, _) {
        final recipes = box.recipes;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mass mass0034'),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          body: recipes.isEmpty
              ? const _EmptyView()
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 96),
                  itemCount: recipes.length,
                  itemBuilder: (context, index) {
                    final recipe = recipes[index];
                    return Dismissible(
                      key: ValueKey(recipe.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        color: Theme.of(context).colorScheme.errorContainer,
                        child: Icon(
                          Icons.delete_outline,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                      confirmDismiss: (direction) => _confirmDelete(context, recipe),
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Hero(
                              tag: 'recipe-emoji-${recipe.id}',
                              child: Material(
                                type: MaterialType.transparency,
                                child: Text(
                                  recipe.emoji,
                                  style: const TextStyle(fontSize: 24),
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            recipe.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${recipe.minutes} min · serves ${recipe.servings}',
                          ),
                          trailing: IconButton(
                            tooltip: recipe.isFavorite
                                ? 'Remove favorite'
                                : 'Add favorite',
                            icon: Icon(
                              recipe.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: recipe.isFavorite
                                  ? Theme.of(context).colorScheme.primary
                                  : null,
                            ),
                            onPressed: () => box.toggleFavorite(recipe.id),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RecipeDetailScreen(
                                  box: box,
                                  id: recipe.id,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RecipeEditScreen(box: box),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add recipe'),
          ),
        );
      },
    );
  }

  Future<bool> _confirmDelete(BuildContext context, Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove recipe?'),
        content: Text('"${recipe.title}" will be removed from your box.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      box.remove(recipe.id);
      return true;
    }
    return false;
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🍽️', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 12),
          Text(
            'Your recipe box is empty',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap "Add recipe" to save your first dish.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
