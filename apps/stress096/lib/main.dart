import 'package:flutter/material.dart';

import 'notes_state.dart';
import 'screens/notes_list_screen.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return NotesScope(
      state: NotesState(),
      child: MaterialApp(
        title: 'Stress stress096',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.dark,
        ),
        themeMode: ThemeMode.system,
        home: const NotesListScreen(),
      ),
    );
  }
}
