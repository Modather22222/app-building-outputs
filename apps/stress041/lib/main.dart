import 'package:flutter/material.dart';

import 'state/notes_store.dart';
import 'ui/notes_list_screen.dart';

void main() {
  runApp(const StressStress041App());
}

class StressStress041App extends StatefulWidget {
  const StressStress041App({super.key});

  static const String appTitle = 'Stress stress041';

  @override
  State<StressStress041App> createState() => _StressStress041AppState();
}

class _StressStress041AppState extends State<StressStress041App> {
  final NotesStore _store = NotesStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: StressStress041App.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: NotesListScreen(store: _store),
    );
  }
}
