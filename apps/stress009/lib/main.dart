import 'package:flutter/material.dart';

import 'recipe_store.dart';
import 'recipe_store_scope.dart';
import 'screens/recipe_list_screen.dart';

void main() {
  runApp(const StressStress009App());
}

class StressStress009App extends StatelessWidget {
  const StressStress009App({super.key});

  @override
  Widget build(BuildContext context) {
    return RecipeStoreScope(
      store: RecipeStore(),
      child: MaterialApp(
        title: 'Stress stress009',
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
      ),
    );
  }
}
