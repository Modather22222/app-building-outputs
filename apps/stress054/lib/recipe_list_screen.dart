import 'package:flutter/material.dart';

import 'recipe.dart';
import 'recipe_detail_screen.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress stress054'),
      ),
      body: ListenableBuilder(
        listenable: widget.box,
        builder: (context, _) {
          final query = _query.trim().toLowerCase();
          final recipes = widget.box.recipes.where((recipe) {
            final matchesQuery = query.isEmpty ||
                recipe.title.toLowerCase().contains(query) ||
                recipe.category.toLowerCase().contains(query);
            final matchesFavorite = !_favoritesOnly || recipe.isFavorite;
            return matchesQuery && matchesFavorite;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search recipes…',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FilterChip(
                    selected: _favoritesOnly,
                    label: const Text('Favorites'),
                    onSelected: (value) => setState(() => _favoritesOnly = value),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: recipes.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: recipes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          final recipe = recipes[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            child: ListTile(
                              leading: Text(
                                recipe.emoji,
                                style: const TextStyle(fontSize: 28),
                              ),
                              title: Text(
                                recipe.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${recipe.category} · ${recipe.minutes} min',
                              ),
                              trailing: IconButton(
                                tooltip: recipe.isFavorite
                                    ? 'Remove from favorites'
                                    : 'Add to favorites',
                                icon: Icon(
                                  recipe.isFavorite
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: recipe.isFavorite
                                      ? Colors.amber.shade700
                                      : null,
                                ),
                                onPressed: () =>
                                    widget.box.toggleFavorite(recipe.id),
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => RecipeDetailScreen(
                                      box: widget.box,
                                      recipe: recipe,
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
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.no_meals,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          const Text('No recipes match your filters.'),
        ],
      ),
    );
  }
}
