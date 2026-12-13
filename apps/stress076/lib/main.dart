import 'package:flutter/material.dart';

import 'screens/notes_list_screen.dart';
import 'state/notes_store.dart';

void main() {
  runApp(const StressStress076App());
}

class StressStress076App extends StatelessWidget {
  const StressStress076App({super.key});

  @override
  Widget build(BuildContext context) {
    return NotesScope(
      store: NotesStore(),
      child: MaterialApp(
        title: 'Stress stress076',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const NotesListScreen(),
      ),
    );
  }

  static ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF6750A4),
        brightness: brightness,
      ),
    );
  }
}
