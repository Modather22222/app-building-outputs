import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/habit_store.dart';

void main() {
  runApp(const BoundApp());
}

class BoundApp extends StatefulWidget {
  const BoundApp({super.key});

  @override
  State<BoundApp> createState() => _BoundAppState();
}

class _BoundAppState extends State<BoundApp> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF4F46E5);
    return MaterialApp(
      title: 'Habit Tracker',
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
      home: HomeScreen(store: _store),
    );
  }
}
