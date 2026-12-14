import 'package:flutter/material.dart';

import 'data/recipe_store.dart';
import 'screens/recipe_list_screen.dart';

void main() => runApp(const RecipeBoxApp());

class RecipeBoxApp extends StatefulWidget {
  const RecipeBoxApp({super.key});

  @override
  State<RecipeBoxApp> createState() => _RecipeBoxAppState();
}

class _RecipeBoxAppState extends State<RecipeBoxApp> {
  final RecipeStore _store = RecipeStore();

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFFB2533E);
    return MaterialApp(
      title: 'Recipe Box',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
      ),
      home: RecipeListScreen(store: _store),
    );
  }
}
