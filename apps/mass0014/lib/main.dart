import 'package:flutter/material.dart';

import 'screens/recipe_list_screen.dart';
import 'state/recipe_box.dart';

void main() {
  runApp(RecipeBoxApp());
}

class RecipeBoxApp extends StatelessWidget {
  RecipeBoxApp({super.key}) : box = RecipeBox();

  final RecipeBox box;

  @override
  Widget build(BuildContext context) {
    final seed = const Color(0xFFD84315);
    return MaterialApp(
      title: 'Mass mass0014',
      debugShowCheckedModeBanner: false,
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
      themeMode: ThemeMode.system,
      home: RecipeListScreen(box: box),
    );
  }
}
