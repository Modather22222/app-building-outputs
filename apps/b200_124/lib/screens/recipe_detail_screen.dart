import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.box,
    required this.recipe,
  });

  final RecipeBox box;
  final Recipe recipe;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> _checkedIngredients = <int>{};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final recipe = widget.recipe;
    return ListenableBuilder(
      listenable: widget.box,
      builder: (context, _) {
        final isFavorite = widget.box.isFavorite(recipe.id);
        final checked = _checkedIngredients.length;
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.name),
            actions: [
              IconButton(
                tooltip:
                    isFavorite ? 'Remove from favorites' : 'Save to favorites',
                onPressed: () => widget.box.toggleFavorite(recipe.id),
                isSelected: isFavorite,
                icon: const Icon(Icons.favorite_border),
                selectedIcon: const Icon(Icons.favorite),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Center(
                child: Hero(
                  tag: 'recipe-emoji-${recipe.id}',
                  child: Container(
                    width: 132,
                    height: 132,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Text(
                      recipe.emoji,
                      style: const TextStyle(fontSize: 68),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                recipe.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                recipe.description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(
                    icon: Icons.schedule,
                    label: '${recipe.minutes} min',
                  ),
                  _InfoChip(
                    icon: Icons.people_outline,
                    label: '${recipe.servings} servings',
                  ),
                  _InfoChip(
                    icon: Icons.local_fire_department_outlined,
                    label: recipe.difficulty,
                  ),
                  _InfoChip(
                    icon: Icons.restaurant_menu,
                    label: recipe.category,
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Text('Ingredients', style: theme.textTheme.titleLarge),
                  const Spacer(),
                  Text(
                    '$checked of ${recipe.ingredients.length} ready',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < recipe.ingredients.length; i++)
                      CheckboxListTile(
                        value: _checkedIngredients.contains(i),
                        onChanged: (value) {
                          setState(() {
                            if (value ?? false) {
                              _checkedIngredients.add(i);
                            } else {
                              _checkedIngredients.remove(i);
                            }
                          });
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                        title: Text(
                          recipe.ingredients[i],
                          style: TextStyle(
                            decoration: _checkedIngredients.contains(i)
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text('Method', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              for (var i = 0; i < recipe.steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          recipe.steps[i],
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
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
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
