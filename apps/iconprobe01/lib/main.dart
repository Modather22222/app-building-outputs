import 'package:flutter/material.dart';

import 'screens/notes_list_screen.dart';
import 'state/notes_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const IconProbeApp());
}

class IconProbeApp extends StatefulWidget {
  const IconProbeApp({super.key});

  @override
  State<IconProbeApp> createState() => _IconProbeAppState();
}

class _IconProbeAppState extends State<IconProbeApp> {
  late final NotesStore _store = NotesStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Icon Probe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: NotesListScreen(store: _store),
    );
  }
}
