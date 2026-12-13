import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'note.dart';

void main() {
  runApp(StressStress001App(store: NotesStore()));
}

class StressStress001App extends StatelessWidget {
  const StressStress001App({super.key, required this.store});

  final NotesStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: store),
    );
  }
}
