import 'package:flutter/material.dart';

import '../data/recipe_store.dart';
import '../models/recipe.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.store,
  });

  final Recipe recipe;
  final RecipeStore store;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> _checkedIngredients = <int>{};

  void _toggleIngredient(int index) {
    setState(() {
      if (!_checkedIngredients.remove(index)) {
        _checkedIngredients.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Recipe recipe = widget.recipe;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
        actions: <Widget>[
          ListenableBuilder(
            listenable: widget.store,
            builder: (BuildContext context, Widget? child) {
              final bool favorite = widget.store.isFavorite(recipe.id);
              return IconButton(
                tooltip:
                    favorite ? 'Remove from favorites' : 'Add to favorites',
                icon: Icon(
                  favorite ? Icons.favorite : Icons.favorite_border,
                  color: favorite ? theme.colorScheme.primary : null,
                ),
                onPressed: () => widget.store.toggleFavorite(recipe.id),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Center(
            child: CircleAvatar(
              radius: 56,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                recipe.emoji,
                style: const TextStyle(fontSize: 56),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            recipe.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _InfoChip(icon: Icons.restaurant, label: recipe.category),
              _InfoChip(
                icon: Icons.schedule,
                label: '${recipe.minutes} min',
              ),
              _InfoChip(
                icon: Icons.people_outline,
                label: '${recipe.servings} servings',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(recipe.description, style: theme.textTheme.bodyLarge),
          if (recipe.ingredients.isNotEmpty) ...<Widget>[
            const SizedBox(height: 24),
            _SectionTitle(
              title: 'Ingredients',
              trailing:
                  '${_checkedIngredients.length}/${recipe.ingredients.length}',
            ),
            const SizedBox(height: 4),
            for (int i = 0; i < recipe.ingredients.length; i++)
              CheckboxListTile(
                value: _checkedIngredients.contains(i),
                onChanged: (_) => _toggleIngredient(i),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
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
          if (recipe.steps.isNotEmpty) ...<Widget>[
            const SizedBox(height: 20),
            const _SectionTitle(title: 'Steps'),
            const SizedBox(height: 8),
            for (int i = 0; i < recipe.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: theme.colorScheme.secondaryContainer,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          recipe.steps[i],
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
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
      avatar: Icon(icon, size: 18),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (trailing != null)
          Text(trailing!, style: theme.textTheme.labelLarge),
      ],
    );
  }
}
