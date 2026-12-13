import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../screens/recipe_detail_screen.dart';
import '../screens/recipe_edit_screen.dart';
import '../state/recipe_box.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  String _query = '';

  void _openDetail(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(box: widget.box, recipeId: recipe.id),
      ),
    );
  }

  Future<void> _addRecipe() async {
    final recipe = await Navigator.of(context).push<Recipe>(
      MaterialPageRoute(builder: (_) => const RecipeEditScreen()),
    );
    if (recipe != null) {
      widget.box.add(recipe);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        backgroundColor: scheme.surfaceContainerHighest,
      ),
      body: ListenableBuilder(
        listenable: widget.box,
        builder: (context, _) {
          final query = _query.trim().toLowerCase();
          final recipes = widget.box.recipes
              .where((recipe) => recipe.title.toLowerCase().contains(query))
              .toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search recipes',
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? Center(
                        child: Text(
                          query.isEmpty
                              ? 'No recipes yet — add one!'
                              : 'No matches for "$_query"',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: recipes.length,
                        itemBuilder: (context, index) {
                          final recipe = recipes[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: ListTile(
                              leading: Icon(
                                recipe.isFavorite ? Icons.favorite : Icons.restaurant_menu,
                                color: recipe.isFavorite ? scheme.primary : null,
                              ),
                              title: Text(recipe.title),
                              subtitle: Text(
                                  '${recipe.prepMinutes} min · ${recipe.ingredients.length} ingredients'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _openDetail(recipe),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addRecipe,
        icon: const Icon(Icons.add),
        label: const Text('New recipe'),
      ),
    );
  }
}
