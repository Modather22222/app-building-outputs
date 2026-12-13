import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/workout_store.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatefulWidget {
  const StressApp({super.key});

  @override
  State<StressApp> createState() => _StressAppState();
}

class _StressAppState extends State<StressApp> {
  final WorkoutStore _store = WorkoutStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress080',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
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
      home: StoreScope(store: _store, child: const HomeScreen()),
    );
  }
}
