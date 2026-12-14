import 'package:flutter/material.dart';

import '../data/recipe_store.dart';
import '../widgets/recipe_card.dart';
import 'add_recipe_screen.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    widget.store.clearFilters();
  }

  Future<void> _openAddRecipe() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddRecipeScreen(store: widget.store),
      ),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recipe added to your box')),
      );
    }
  }

  void _openRecipe(String recipeId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(
          store: widget.store,
          recipeId: recipeId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final theme = Theme.of(context);
        final recipes = store.visibleRecipes;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Recipe Box'),
            actions: <Widget>[
              IconButton(
                tooltip: store.favoritesOnly
                    ? 'Showing favorites only'
                    : 'Show favorites only',
                onPressed: store.toggleFavoritesOnly,
                icon: Icon(
                  store.favoritesOnly
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: store.favoritesOnly ? theme.colorScheme.primary : null,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddRecipe,
            icon: const Icon(Icons.add),
            label: const Text('New recipe'),
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: store.setQuery,
                    decoration: InputDecoration(
                      hintText: 'Search recipes or ingredients',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                store.setQuery('');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('All'),
                          selected: store.category == null,
                          onSelected: (_) => store.setCategory(null),
                        ),
                      ),
                      for (final category in store.categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: store.category == category,
                            onSelected: (selected) => store.setCategory(
                              selected ? category : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: recipes.isEmpty
                      ? _EmptyState(
                          favoritesOnly: store.favoritesOnly,
                          onClear: _clearFilters,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: recipes.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final recipe = recipes[index];
                            return RecipeCard(
                              recipe: recipe,
                              isFavorite: store.isFavorite(recipe.id),
                              onFavorite: () =>
                                  store.toggleFavorite(recipe.id),
                              onTap: () => _openRecipe(recipe.id),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.favoritesOnly, required this.onClear});

  final bool favoritesOnly;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              favoritesOnly ? '💛' : '🔍',
              style: const TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 12),
            Text(
              favoritesOnly ? 'No favorites yet' : 'No recipes found',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              favoritesOnly
                  ? 'Tap the heart on a recipe to keep it here.'
                  : 'Try a different search or category.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onClear,
              child: const Text('Clear filters'),
            ),
          ],
        ),
      ),
    );
  }
}
