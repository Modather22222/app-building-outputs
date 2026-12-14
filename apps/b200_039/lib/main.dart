import 'package:flutter/material.dart';

void main() {
  runApp(const RecipeBoxApp());
}

class RecipeBoxApp extends StatelessWidget {
  const RecipeBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFFB5543B);
    return MaterialApp(
      title: 'Recipe Box',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.description,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String emoji;
  final String category;
  final int minutes;
  final int servings;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
}

const List<Recipe> _seedRecipes = [
  Recipe(
    id: 'pancakes',
    title: 'Fluffy Pancakes',
    emoji: '🥞',
    category: 'Breakfast',
    minutes: 20,
    servings: 2,
    description:
        'Light, golden pancakes that stack beautifully with butter and maple syrup.',
    ingredients: [
      '1½ cups all-purpose flour',
      '3½ tsp baking powder',
      '1 tbsp sugar',
      '1¼ cups milk',
      '1 egg',
      '3 tbsp melted butter',
      'Pinch of salt',
    ],
    steps: [
      'Whisk the flour, baking powder, sugar and salt together in a large bowl.',
      'Beat in the milk, egg and melted butter until the batter is smooth.',
      'Heat a lightly oiled pan over medium-high heat.',
      'Pour about ¼ cup of batter per pancake and cook until bubbles form.',
      'Flip and cook until golden brown on both sides. Serve warm.',
    ],
  ),
  Recipe(
    id: 'omelette',
    title: 'Garden Omelette',
    emoji: '🍳',
    category: 'Breakfast',
    minutes: 15,
    servings: 2,
    description:
        'A quick veggie-packed omelette with peppers, spinach and melted cheese.',
    ingredients: [
      '4 eggs',
      '1 bell pepper, diced',
      '1 handful baby spinach',
      '¼ cup shredded cheddar',
      '1 tbsp olive oil',
      'Salt and pepper to taste',
    ],
    steps: [
      'Whisk the eggs with salt and pepper.',
      'Sauté the pepper in olive oil until softened.',
      'Add the spinach and cook until just wilted.',
      'Pour in the eggs and cook over medium heat until nearly set.',
      'Sprinkle with cheese, fold in half and serve immediately.',
    ],
  ),
  Recipe(
    id: 'pasta',
    title: 'Tomato Basil Pasta',
    emoji: '🍝',
    category: 'Dinner',
    minutes: 30,
    servings: 4,
    description:
        'A bright weeknight pasta with a simple garlic, tomato and basil sauce.',
    ingredients: [
      '400 g spaghetti',
      '2 tbsp olive oil',
      '3 garlic cloves, sliced',
      '800 g canned tomatoes',
      '1 bunch fresh basil',
      'Salt, pepper and a pinch of chilli flakes',
      'Parmesan to serve',
    ],
    steps: [
      'Cook the spaghetti in salted water until al dente.',
      'Warm the olive oil and gently fry the garlic until fragrant.',
      'Add the tomatoes and chilli flakes and simmer for 15 minutes.',
      'Stir in the basil and season to taste.',
      'Toss the pasta with the sauce and finish with parmesan.',
    ],
  ),
  Recipe(
    id: 'chicken',
    title: 'Lemon Herb Chicken',
    emoji: '🍗',
    category: 'Dinner',
    minutes: 45,
    servings: 4,
    description:
        'Juicy chicken thighs roasted with lemon, garlic and fresh herbs.',
    ingredients: [
      '8 chicken thighs',
      '2 lemons, zested and juiced',
      '3 garlic cloves, minced',
      '2 tbsp olive oil',
      '1 tsp dried oregano',
      'Fresh rosemary and thyme',
      'Salt and pepper',
    ],
    steps: [
      'Heat the oven to 200°C and arrange the chicken in a baking dish.',
      'Mix the lemon, garlic, oil and herbs and pour over the chicken.',
      'Season generously with salt and pepper.',
      'Roast for 35–40 minutes until golden and cooked through.',
      'Rest for 5 minutes and spoon the pan juices over the top.',
    ],
  ),
  Recipe(
    id: 'buddha-bowl',
    title: 'Rainbow Buddha Bowl',
    emoji: '🥗',
    category: 'Lunch',
    minutes: 25,
    servings: 2,
    description:
        'A colorful grain bowl with roasted vegetables, chickpeas and tahini.',
    ingredients: [
      '1 cup cooked quinoa',
      '1 can chickpeas, drained',
      '1 sweet potato, cubed',
      '1 cup broccoli florets',
      '1 avocado, sliced',
      '2 tbsp tahini',
      '1 lemon, juiced',
    ],
    steps: [
      'Heat the oven to 200°C and roast the sweet potato and broccoli.',
      'Toss the chickpeas with oil and spices and roast until crisp.',
      'Whisk the tahini with lemon juice and a splash of water.',
      'Divide the quinoa between two bowls.',
      'Top with the roasted vegetables, chickpeas and avocado, then drizzle with tahini.',
    ],
  ),
  Recipe(
    id: 'soup',
    title: 'Creamy Mushroom Soup',
    emoji: '🍲',
    category: 'Dinner',
    minutes: 40,
    servings: 4,
    description:
        'A silky, comforting soup full of earthy mushrooms and thyme.',
    ingredients: [
      '500 g mushrooms, sliced',
      '1 onion, diced',
      '2 garlic cloves, minced',
      '2 tbsp butter',
      '3 tbsp flour',
      '750 ml vegetable stock',
      '200 ml cream',
      'Fresh thyme',
    ],
    steps: [
      'Melt the butter and soften the onion and garlic.',
      'Add the mushrooms and cook until browned.',
      'Stir in the flour and cook for one minute.',
      'Pour in the stock and simmer for 15 minutes.',
      'Blend until smooth, stir in the cream and thyme, and season.',
    ],
  ),
  Recipe(
    id: 'parfait',
    title: 'Berry Yogurt Parfait',
    emoji: '🫐',
    category: 'Snack',
    minutes: 5,
    servings: 1,
    description:
        'Layers of creamy yogurt, crunchy granola and fresh berries in a glass.',
    ingredients: [
      '1 cup Greek yogurt',
      '½ cup mixed berries',
      '¼ cup granola',
      '1 tsp honey',
    ],
    steps: [
      'Spoon a third of the yogurt into a glass.',
      'Add a layer of berries and granola.',
      'Repeat the layers until the glass is full.',
      'Finish with a drizzle of honey and a few extra berries.',
    ],
  ),
  Recipe(
    id: 'cookies',
    title: 'Chocolate Chip Cookies',
    emoji: '🍪',
    category: 'Dessert',
    minutes: 35,
    servings: 12,
    description:
        'Chewy, buttery cookies loaded with melting chocolate chips.',
    ingredients: [
      '2¼ cups all-purpose flour',
      '1 tsp baking soda',
      '1 cup butter, softened',
      '¾ cup brown sugar',
      '½ cup white sugar',
      '2 eggs',
      '2 cups chocolate chips',
      '1 tsp vanilla extract',
    ],
    steps: [
      'Heat the oven to 180°C and line two baking trays.',
      'Cream the butter and sugars until light and fluffy.',
      'Beat in the eggs and vanilla, then fold in the flour and baking soda.',
      'Stir through the chocolate chips.',
      'Scoop onto the trays and bake for 10–12 minutes until golden.',
    ],
  ),
];

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = _seedRecipes;

  final List<Recipe> _recipes;
  final Set<String> _favorites = <String>{};

  List<Recipe> get recipes => _recipes;

  int get favoriteCount => _favorites.length;

  bool isFavorite(String id) => _favorites.contains(id);

  void toggleFavorite(String id) {
    if (!_favorites.add(id)) {
      _favorites.remove(id);
    }
    notifyListeners();
  }

  List<String> get categories {
    final set = <String>{for (final recipe in _recipes) recipe.category};
    return set.toList()..sort();
  }

  List<Recipe> filtered({
    String query = '',
    String? category,
    bool favoritesOnly = false,
  }) {
    final q = query.trim().toLowerCase();
    return _recipes.where((recipe) {
      if (favoritesOnly && !_favorites.contains(recipe.id)) return false;
      if (category != null && recipe.category != category) return false;
      if (q.isEmpty) return true;
      return recipe.title.toLowerCase().contains(q) ||
          recipe.category.toLowerCase().contains(q) ||
          recipe.ingredients.any((item) => item.toLowerCase().contains(q));
    }).toList();
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RecipeStore _store = RecipeStore();
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  String? _category;
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    _store.dispose();
    super.dispose();
  }

  void _openRecipe(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(recipe: recipe, store: _store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        actions: [
          IconButton(
            tooltip: _favoritesOnly ? 'Show all recipes' : 'Show favorites',
            onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
            icon: Icon(
              _favoritesOnly ? Icons.favorite : Icons.favorite_border,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final recipes = _store.filtered(
            query: _query,
            category: _category,
            favoritesOnly: _favoritesOnly,
          );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search recipes or ingredients',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: _category == null,
                        onSelected: (_) => setState(() => _category = null),
                      ),
                    ),
                    for (final category in _store.categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: _category == category,
                          onSelected: (selected) => setState(
                            () => _category = selected ? category : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? _EmptyState(
                        favoritesOnly: _favoritesOnly,
                        onReset: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _category = null;
                            _favoritesOnly = false;
                          });
                        },
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 680;
                          final padding = const EdgeInsets.fromLTRB(
                            16,
                            8,
                            16,
                            24,
                          );
                          if (wide) {
                            final width =
                                (constraints.maxWidth - 48) / 2;
                            return GridView.builder(
                              padding: padding,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 16,
                                    mainAxisExtent: 132,
                                  ),
                              itemCount: recipes.length,
                              itemBuilder: (context, index) => _RecipeCard(
                                recipe: recipes[index],
                                width: width,
                                favorite: _store.isFavorite(
                                  recipes[index].id,
                                ),
                                onTap: () => _openRecipe(recipes[index]),
                                onFavorite: () =>
                                    _store.toggleFavorite(recipes[index].id),
                              ),
                            );
                          }
                          return ListView.separated(
                            padding: padding,
                            itemCount: recipes.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) => _RecipeCard(
                              recipe: recipes[index],
                              favorite: _store.isFavorite(recipes[index].id),
                              onTap: () => _openRecipe(recipes[index]),
                              onFavorite: () =>
                                  _store.toggleFavorite(recipes[index].id),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Text(
          '${_store.recipes.length} recipes · ${_store.favoriteCount} favorites',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.favorite,
    required this.onTap,
    required this.onFavorite,
    this.width,
  });

  final Recipe recipe;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Hero(
                tag: 'recipe-${recipe.id}',
                child: Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    recipe.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${recipe.category} · ${recipe.minutes} min',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.restaurant,
                          size: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${recipe.ingredients.length} ingredients',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: favorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                onPressed: onFavorite,
                icon: Icon(
                  favorite ? Icons.favorite : Icons.favorite_border,
                  color: favorite ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (width == null) return card;
    return SizedBox(width: width, child: card);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.favoritesOnly, required this.onReset});

  final bool favoritesOnly;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              favoritesOnly ? '💔' : '🔍',
              style: const TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 12),
            Text(
              favoritesOnly
                  ? 'No favorites yet'
                  : 'No recipes match your search',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              favoritesOnly
                  ? 'Tap the heart on a recipe to save it here.'
                  : 'Try a different keyword or category.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onReset,
              child: const Text('Reset filters'),
            ),
          ],
        ),
      ),
    );
  }
}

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
  final Set<int> _checked = <int>{};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final recipe = widget.recipe;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final favorite = widget.store.isFavorite(recipe.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: [
              IconButton(
                tooltip: favorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                onPressed: () => widget.store.toggleFavorite(recipe.id),
                icon: Icon(
                  favorite ? Icons.favorite : Icons.favorite_border,
                  color: favorite ? scheme.primary : null,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Hero(
                tag: 'recipe-${recipe.id}',
                child: Material(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(28),
                  child: SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: Center(
                      child: Text(
                        recipe.emoji,
                        style: const TextStyle(fontSize: 80),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                recipe.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                recipe.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaChip(icon: Icons.category, label: recipe.category),
                  _MetaChip(
                    icon: Icons.schedule,
                    label: '${recipe.minutes} min',
                  ),
                  _MetaChip(
                    icon: Icons.people,
                    label: '${recipe.servings} servings',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionHeader(
                title: 'Ingredients',
                trailing: '${_checked.length}/${recipe.ingredients.length}',
              ),
              const SizedBox(height: 4),
              for (var i = 0; i < recipe.ingredients.length; i++)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _checked.contains(i),
                  onChanged: (value) => setState(() {
                    if (value == true) {
                      _checked.add(i);
                    } else {
                      _checked.remove(i);
                    }
                  }),
                  title: Text(
                    recipe.ingredients[i],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      decoration: _checked.contains(i)
                          ? TextDecoration.lineThrough
                          : null,
                      color: _checked.contains(i)
                          ? scheme.onSurfaceVariant
                          : null,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              const _SectionHeader(title: 'Method'),
              const SizedBox(height: 8),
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
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          recipe.steps[i],
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Center(
                child: FilledButton.icon(
                  onPressed: () => widget.store.toggleFavorite(recipe.id),
                  icon: Icon(
                    favorite ? Icons.favorite : Icons.favorite_border,
                  ),
                  label: Text(
                    favorite ? 'Saved to favorites' : 'Save to favorites',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
