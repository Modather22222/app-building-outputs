import 'package:flutter/material.dart';

import 'screens/workout_log_screen.dart';

void main() => runApp(const WorkoutLogApp());

class WorkoutLogApp extends StatelessWidget {
  const WorkoutLogApp({super.key});

  static const _seedColor = Color(0xFFEF6C00);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound b200_015',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
      ),
      home: const WorkoutLogScreen(),
    );
  }
}
