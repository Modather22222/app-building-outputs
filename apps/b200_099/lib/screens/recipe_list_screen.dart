import 'package:flutter/material.dart';

import '../data/recipe_store.dart';
import '../models/recipe.dart';
import 'add_recipe_screen.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  String _query = '';
  bool _favoritesOnly = false;

  Future<void> _openAddRecipe(BuildContext context) async {
    await Navigator.of(context).push<Recipe>(
      MaterialPageRoute<Recipe>(
        builder: (_) => AddRecipeScreen(store: widget.store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        actions: <Widget>[
          IconButton(
            tooltip: _favoritesOnly ? 'Show all recipes' : 'Show favorites only',
            isSelected: _favoritesOnly,
            icon: Icon(
              _favoritesOnly ? Icons.favorite : Icons.favorite_border,
            ),
            onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddRecipe(context),
        icon: const Icon(Icons.add),
        label: const Text('Add recipe'),
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (BuildContext context, Widget? child) {
          final String query = _query.trim().toLowerCase();
          final List<Recipe> recipes = widget.store.recipes.where((Recipe recipe) {
            final bool matchesQuery = query.isEmpty ||
                recipe.name.toLowerCase().contains(query) ||
                recipe.category.toLowerCase().contains(query);
            final bool matchesFavorite =
                !_favoritesOnly || widget.store.isFavorite(recipe.id);
            return matchesQuery && matchesFavorite;
          }).toList();

          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SearchBar(
                  hintText: 'Search recipes or categories',
                  leading: const Icon(Icons.search),
                  elevation: const WidgetStatePropertyAll<double>(1),
                  onChanged: (String value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? _EmptyState(
                        favoritesOnly: _favoritesOnly,
                        hasQuery: query.isNotEmpty,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                        itemCount: recipes.length,
                        itemBuilder: (BuildContext context, int index) {
                          return _RecipeCard(
                            recipe: recipes[index],
                            store: widget.store,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe, required this.store});

  final Recipe recipe;
  final RecipeStore store;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool favorite = store.isFavorite(recipe.id);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        onTap: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => RecipeDetailScreen(recipe: recipe, store: store),
            ),
          );
        },
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: colors.primaryContainer,
          child: Text(recipe.emoji, style: const TextStyle(fontSize: 24)),
        ),
        title: Text(
          recipe.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('${recipe.category} · ${recipe.minutes} min'),
        ),
        trailing: IconButton(
          tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
          icon: Icon(
            favorite ? Icons.favorite : Icons.favorite_border,
            color: favorite ? colors.primary : null,
          ),
          onPressed: () => store.toggleFavorite(recipe.id),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.favoritesOnly, required this.hasQuery});

  final bool favoritesOnly;
  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    final String message;
    if (hasQuery) {
      message = 'No recipes match your search.';
    } else if (favoritesOnly) {
      message = 'No favorites yet. Tap the heart on a recipe.';
    } else {
      message = 'Your recipe box is empty. Add your first recipe!';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text('🍳', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
