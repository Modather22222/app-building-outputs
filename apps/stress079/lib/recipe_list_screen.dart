import 'package:flutter/material.dart';

import 'add_recipe_sheet.dart';
import 'recipe.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatelessWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
      ),
      body: ListenableBuilder(
        listenable: box,
        builder: (context, _) {
          final recipes = box.recipes;
          if (recipes.isEmpty) {
            return const Center(
              child: Text(
                'No recipes yet.\nTap + to add your first one.',
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: SizedBox(
                    width: 40,
                    child: Center(
                      child: Text(
                        recipe.emoji,
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                  ),
                  title: Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    recipe.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: recipe.isFavorite
                      ? Icon(
                          Icons.favorite,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            RecipeDetailScreen(box: box, recipeId: recipe.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add recipe',
        onPressed: () => showAddRecipeSheet(context, box),
        child: const Icon(Icons.add),
      ),
    );
  }
}
