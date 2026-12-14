import 'package:flutter/material.dart';

import 'screens/workout_log_screen.dart';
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
  static const Color _seed = Color(0xFF2E7D5B);

  late final WorkoutStore _store = WorkoutStore.seeded();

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
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      home: WorkoutLogScreen(store: _store),
    );
  }
}
