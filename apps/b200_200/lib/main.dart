import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/workout_log.dart';

void main() {
  runApp(BoundApp(log: WorkoutLog()));
}

class BoundApp extends StatelessWidget {
  const BoundApp({super.key, required this.log});

  final WorkoutLog log;

  static const Color _seed = Color(0xFF0F9D8B);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound',
      debugShowCheckedModeBanner: false,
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
      themeMode: ThemeMode.system,
      home: HomeScreen(log: log),
    );
  }
}
