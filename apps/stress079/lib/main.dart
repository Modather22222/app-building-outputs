import 'package:flutter/material.dart';

import 'recipe.dart';
import 'recipe_list_screen.dart';

void main() {
  runApp(const StressStress079App());
}

class StressStress079App extends StatelessWidget {
  const StressStress079App({super.key});

  @override
  Widget build(BuildContext context) {
    final RecipeBox box = RecipeBox();
    return MaterialApp(
      title: 'Stress stress079',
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
      home: RecipeListScreen(box: box),
    );
  }
}
