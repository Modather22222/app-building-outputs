import 'package:flutter/material.dart';

import 'data/sample_recipes.dart';
import 'screens/recipe_list_screen.dart';
import 'state/recipe_box.dart';

void main() {
  runApp(MassMass0044App(box: RecipeBox(seed: sampleRecipes)));
}

class MassMass0044App extends StatelessWidget {
  const MassMass0044App({super.key, required this.box});

  final RecipeBox box;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mass mass0044',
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
