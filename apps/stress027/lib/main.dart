import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/habit_store.dart';

void main() {
  runApp(StressApp(store: HabitStore()));
}

class StressApp extends StatelessWidget {
  const StressApp({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress',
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
      home: HomeScreen(store: store),
    );
  }
}
