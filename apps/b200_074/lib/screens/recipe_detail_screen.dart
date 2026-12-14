import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({
    super.key,
    required this.box,
    required this.recipeId,
  });

  final RecipeBox box;
  final String recipeId;

  Future<void> _confirmDelete(BuildContext context) async {
    final Recipe? recipe = box.byId(recipeId);
    if (recipe == null) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete recipe?'),
          content: Text('“${recipe.title}” will be removed from your box.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      box.remove(recipeId);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: box,
      builder: (BuildContext context, Widget? child) {
        final Recipe? recipe = box.byId(recipeId);
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This recipe is no longer available.')),
          );
        }
        final ColorScheme colors = Theme.of(context).colorScheme;
        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                actions: <Widget>[
                  IconButton(
                    tooltip: recipe.favorite
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                    onPressed: () => box.toggleFavorite(recipe.id),
                    icon: Icon(
                      recipe.favorite ? Icons.favorite : Icons.favorite_border,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete recipe',
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          colors.primaryContainer,
                          colors.secondaryContainer,
                        ],
                      ),
                    ),
                    child: Center(
                      child: Hero(
                        tag: 'recipe-emoji-${recipe.id}',
                        child: Text(
                          recipe.emoji,
                          style: const TextStyle(fontSize: 96),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    Text(
                      recipe.title,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      recipe.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _InfoChip(
                          icon: Icons.schedule,
                          label: '${recipe.minutes} min',
                        ),
                        _InfoChip(
                          icon: Icons.people_outline,
                          label: 'Serves ${recipe.servings}',
                        ),
                        ...recipe.tags.map(
                          (String tag) => _InfoChip(
                            icon: Icons.local_offer_outlined,
                            label: tag,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _SectionHeader(
                      title: 'Ingredients',
                      trailing: '${recipe.ingredients.length} items',
                    ),
                    const SizedBox(height: 8),
                    ...recipe.ingredients.map(
                      (String ingredient) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(Icons.check_circle_outline, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(ingredient)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _SectionHeader(
                      title: 'Method',
                      trailing: '${recipe.steps.length} steps',
                    ),
                    const SizedBox(height: 8),
                    ...List<Widget>.generate(recipe.steps.length, (int i) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: colors.primaryContainer,
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(recipe.steps[i]),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          trailing,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
