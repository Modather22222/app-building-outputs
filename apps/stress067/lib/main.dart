import 'package:flutter/material.dart';

import 'habit_list_screen.dart';

void main() {
  runApp(const StressStress067App());
}

class StressStress067App extends StatelessWidget {
  const StressStress067App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress067',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const HabitListScreen(),
    );
  }
}
