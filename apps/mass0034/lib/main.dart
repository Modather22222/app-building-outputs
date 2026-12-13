import 'package:flutter/material.dart';

import 'screens/recipe_list_screen.dart';
import 'state/recipe_box.dart';

void main() {
  runApp(const MassApp());
}

class MassApp extends StatefulWidget {
  const MassApp({super.key});

  @override
  State<MassApp> createState() => _MassAppState();
}

class _MassAppState extends State<MassApp> {
  late final RecipeBox _box = RecipeBox(seed: RecipeBox.sampleRecipes);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mass mass0034',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: RecipeListScreen(box: _box),
    );
  }
}
