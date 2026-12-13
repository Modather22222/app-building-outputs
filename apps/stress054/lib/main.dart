import 'package:flutter/material.dart';

import 'recipe.dart';
import 'recipe_list_screen.dart';

class StressStress054App extends StatelessWidget {
  const StressStress054App({super.key, required this.box});

  final RecipeBox box;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress054',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: RecipeListScreen(box: box),
    );
  }
}

void main() {
  runApp(StressStress054App(box: RecipeBox()));
}
