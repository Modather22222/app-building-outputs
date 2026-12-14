import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/workout_store.dart';

void main() {
  runApp(const WorkoutLogApp());
}

class WorkoutLogApp extends StatefulWidget {
  const WorkoutLogApp({super.key});

  @override
  State<WorkoutLogApp> createState() => _WorkoutLogAppState();
}

class _WorkoutLogAppState extends State<WorkoutLogApp> {
  final WorkoutStore _store = WorkoutStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00696E)),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4DD9E0),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: _store),
    );
  }
}
