import 'package:flutter/material.dart';

import 'screens/recipe_list_screen.dart';
import 'state/recipe_box.dart';

void main() {
  runApp(const RecipeBoxApp());
}

class RecipeBoxApp extends StatefulWidget {
  const RecipeBoxApp({super.key});

  @override
  State<RecipeBoxApp> createState() => _RecipeBoxAppState();
}

class _RecipeBoxAppState extends State<RecipeBoxApp> {
  final RecipeBox _box = RecipeBox();

  @override
  void dispose() {
    _box.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFFB45309);
    return MaterialApp(
      title: 'Bound b200_124',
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
      home: RecipeListScreen(box: _box),
    );
  }
}
