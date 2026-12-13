import 'package:flutter/material.dart';

import 'screens/notes_list_screen.dart';

void main() {
  runApp(const StressStress081App());
}

class StressStress081App extends StatelessWidget {
  const StressStress081App({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Colors.indigo;
    return MaterialApp(
      title: 'Stress stress081',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const NotesListScreen(),
    );
  }
}
