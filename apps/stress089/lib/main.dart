import 'package:flutter/material.dart';

void main() {
  runApp(const StressStress089App());
}

class StressStress089App extends StatelessWidget {
  const StressStress089App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress089',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const RecipeListScreen(),
    );
  }
}

class Recipe {
  const Recipe({
    required this.title,
    required this.emoji,
    required this.description,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
  });

  final String title;
  final String emoji;
  final String description;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;

  String get meta => '$minutes min · $servings servings';
}

/// In-memory recipe box state. Swap the seed list for a database later.
class RecipeBox extends ChangeNotifier {
  RecipeBox() : _recipes = seedRecipes;

  final List<Recipe> _recipes;
  final Set<int> _favoriteIds = {};

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  bool isFavorite(Recipe recipe) => _favoriteIds.contains(_recipes.indexOf(recipe));

  void toggleFavorite(Recipe recipe) {
    final index = _recipes.indexOf(recipe);
    if (index < 0) return;
    if (!_favoriteIds.remove(index)) _favoriteIds.add(index);
    notifyListeners();
  }

  static const List<Recipe> seedRecipes = [
    Recipe(
      title: 'Buttermilk Pancakes',
      emoji: '🥞',
      description: 'Fluffy weekend pancakes with a golden crust.',
      minutes: 25,
      servings: 4,
      ingredients: [
        '2 cups all-purpose flour',
        '2 tbsp sugar',
        '1 tsp baking powder',
        '2 cups buttermilk',
        '2 large eggs',
        '2 tbsp melted butter',
      ],
      steps: [
        'Whisk the dry ingredients together in a large bowl.',
        'Beat in buttermilk, eggs, and melted butter until just combined.',
        'Rest the batter for 5 minutes while the pan heats.',
        'Pour 1/4-cup rounds onto a greased medium-heat pan.',
        'Flip when bubbles pop across the surface, about 2 minutes.',
        'Serve stacked with syrup and fruit.',
      ],
    ),
    Recipe(
      title: 'Weeknight Fried Rice',
      emoji: '🍚',
      description: 'A 15-minute cleanup dinner for leftover rice.',
      minutes: 15,
      servings: 2,
      ingredients: [
        '3 cups cooked day-old rice',
        '2 eggs, beaten',
        '1 cup frozen peas and carrots',
        '2 tbsp soy sauce',
        '1 tsp sesame oil',
        '2 cloves garlic, minced',
      ],
      steps: [
        'Scramble the eggs in a hot oiled skillet and set aside.',
        'Sear the garlic and vegetables for 1 minute.',
        'Add rice, breaking up clumps, and fry until toasted.',
        'Return eggs, splash in soy sauce and sesame oil, toss.',
        'Finish with scallions and serve hot.',
      ],
    ),
    Recipe(
      title: 'Lemon Garlic Salmon',
      emoji: '🍋',
      description: 'Sheet-pan salmon with a bright citrus finish.',
      minutes: 30,
      servings: 3,
      ingredients: [
        '3 salmon fillets',
        '1 lemon, sliced',
        '4 cloves garlic, minced',
        '2 tbsp olive oil',
        '1 tsp smoked paprika',
        'Salt and black pepper',
      ],
      steps: [
        'Heat the oven to 200°C / 400°F.',
        'Whisk oil, garlic, paprika, salt, and pepper.',
        'Coat the fillets and arrange on a lined sheet pan.',
        'Top with lemon slices and roast for 12-15 minutes.',
        'Rest 3 minutes, then spoon pan juices over the fish.',
      ],
    ),
    Recipe(
      title: 'Caprese Salad',
      emoji: '🥗',
      description: 'Three ingredients, five minutes, zero cooking.',
      minutes: 5,
      servings: 2,
      ingredients: [
        '3 ripe tomatoes',
        '200 g fresh mozzarella',
        'A handful of basil leaves',
        '2 tbsp extra-virgin olive oil',
        'Balsamic glaze',
        'Flaky salt',
      ],
      steps: [
        'Slice tomatoes and mozzarella into even rounds.',
        'Shingle them alternately on a platter.',
        'Tuck basil leaves between the layers.',
        'Drizzle with olive oil and balsamic glaze.',
        'Season with flaky salt and cracked pepper.',
      ],
    ),
  ];
}

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  final RecipeBox _box = RecipeBox();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final recipes = _box.recipes
        .where((r) => r.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        centerTitle: false,
        backgroundColor: scheme.surfaceContainerHighest,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAboutDialog(
          context: context,
          applicationName: 'Stress stress089',
          applicationVersion: '1.0.0',
          children: [const Text('A small in-memory recipe box MVP.')],
        ),
        child: const Icon(Icons.info_outline),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search recipes',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: recipes.isEmpty
                ? const Center(child: Text('No recipes match your search.'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: recipes.length,
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: Text(
                            recipe.emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                          title: Text(
                            recipe.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(recipe.meta),
                          trailing: IconButton(
                            icon: Icon(
                              _box.isFavorite(recipe)
                                  ? Icons.star
                                  : Icons.star_border,
                              color: scheme.primary,
                            ),
                            onPressed: () =>
                                setState(() => _box.toggleFavorite(recipe)),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RecipeDetailScreen(
                                  recipe: recipe,
                                  box: _box,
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
      ),
    );
  }
}

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipe, required this.box});

  final Recipe recipe;
  final RecipeBox box;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final recipe = widget.recipe;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        backgroundColor: scheme.surfaceContainerHighest,
        actions: [
          IconButton(
            tooltip: 'Favorite',
            icon: Icon(
              widget.box.isFavorite(recipe) ? Icons.star : Icons.star_border,
            ),
            onPressed: () => setState(() => widget.box.toggleFavorite(recipe)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 160,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(recipe.emoji, style: const TextStyle(fontSize: 72)),
          ),
          const SizedBox(height: 16),
          Text(
            recipe.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          Chip(
            avatar: const Icon(Icons.schedule, size: 18),
            label: Text(recipe.meta),
          ),
          const SizedBox(height: 24),
          Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final ingredient in recipe.ingredients)
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.check_circle_outline,
                        color: scheme.primary, size: 20),
                    title: Text(ingredient),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Steps', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (var i = 0; i < recipe.steps.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: scheme.primary,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(recipe.steps[i])),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
