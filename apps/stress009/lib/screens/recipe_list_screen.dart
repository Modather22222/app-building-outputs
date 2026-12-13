import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../recipe_store.dart';
import '../recipe_store_scope.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatelessWidget {
  const RecipeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RecipeStore store = RecipeStoreScope.of(context);
    final List<Recipe> recipes = store.recipes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        centerTitle: false,
      ),
      body: recipes.isEmpty
          ? const Center(child: Text('No recipes yet — add one below!'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: recipes.length,
              itemBuilder: (BuildContext context, int index) {
                final Recipe recipe = recipes[index];
                return _RecipeCard(recipe: recipe);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context, store),
        icon: const Icon(Icons.add),
        label: const Text('Add recipe'),
      ),
    );
  }

  Future<void> _showAddSheet(BuildContext context, RecipeStore store) {
    final TextEditingController titleController = TextEditingController();
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'New recipe',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Recipe name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    final String title = titleController.text.trim();
                    if (title.isEmpty) {
                      return;
                    }
                    store.add(
                      Recipe(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        title: title,
                        emoji: '🍽️',
                        description: 'Added by you. Fill in the details later!',
                        ingredients: const <String>['Add ingredients…'],
                        steps: const <String>['Add steps…'],
                        minutes: 15,
                      ),
                    );
                    Navigator.of(sheetContext).pop();
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final RecipeStore store = RecipeStoreScope.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Text(recipe.emoji, style: const TextStyle(fontSize: 32)),
        title: Text(
          recipe.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text('${recipe.minutes} min • ${recipe.description}'),
        trailing: IconButton(
          icon: Icon(
            recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: recipe.isFavorite
                ? Theme.of(context).colorScheme.error
                : null,
          ),
          onPressed: () => store.toggleFavorite(recipe.id),
          tooltip: 'Favorite',
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (BuildContext context) =>
                  RecipeDetailScreen(recipeId: recipe.id),
            ),
          );
        },
      ),
    );
  }
}
