import 'package:flutter/material.dart';

import 'screens/expense_list_screen.dart';
import 'state/expense_store.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  static const Color _seed = Color(0xFF00695C);

  final ExpenseStore _store = ExpenseStore.seeded();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound b200_003',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seed,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seed,
        brightness: Brightness.dark,
      ),
      home: ExpenseListScreen(store: _store),
    );
  }
}
