import 'package:flutter/material.dart';

import 'state/vault.dart';
import 'ui/notes_page.dart';

void main() {
  runApp(const PasswordNoteKeeperApp());
}

class PasswordNoteKeeperApp extends StatelessWidget {
  const PasswordNoteKeeperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return VaultScope(
      vault: Vault(),
      child: MaterialApp(
        title: 'Load test b2load17',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true),
        darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
        themeMode: ThemeMode.system,
        home: const NotesPage(),
      ),
    );
  }
}
