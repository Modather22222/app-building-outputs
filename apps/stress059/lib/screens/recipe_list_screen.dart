import 'package:flutter/material.dart';

import '../screens/add_recipe_dialog.dart';
import '../screens/recipe_detail_screen.dart';
import '../state/recipe_box.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  String _query = '';
  bool _favoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final box = widget.box;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
      ),
      body: ListenableBuilder(
        listenable: box,
        builder: (context, _) {
          final query = _query.trim().toLowerCase();
          final recipes = box.recipes.where((recipe) {
            final matchesQuery = query.isEmpty ||
                recipe.title.toLowerCase().contains(query) ||
                recipe.description.toLowerCase().contains(query);
            final matchesFavorite = !_favoritesOnly || recipe.isFavorite;
            return matchesQuery && matchesFavorite;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search recipes',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Favorites only'),
                      selected: _favoritesOnly,
                      onSelected: (value) =>
                          setState(() => _favoritesOnly = value),
                    ),
                    const Spacer(),
                    Text(
                      '${recipes.length} recipe(s)',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: recipes.isEmpty
                    ? const Center(
                        child: Text('No recipes found. Add one with the + button!'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: recipes.length,
                        itemBuilder: (context, index) {
                          final recipe = recipes[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            child: ListTile(
                              leading: Hero(
                                tag: 'recipe-emoji-${recipe.id}',
                                child: Text(
                                  recipe.emoji,
                                  style: const TextStyle(fontSize: 28),
                                ),
                              ),
                              title: Text(recipe.title),
                              subtitle: Text(
                                recipe.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  recipe.isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                ),
                                tooltip: recipe.isFavorite
                                    ? 'Remove from favorites'
                                    : 'Add to favorites',
                                onPressed: () => box.toggleFavorite(recipe.id),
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
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddDialog,
        tooltip: 'Add recipe',
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _openAddDialog() async {
    final recipe = await showAddRecipeDialog(context);
    if (recipe != null) {
      widget.box.add(recipe);
    }
  }
}
