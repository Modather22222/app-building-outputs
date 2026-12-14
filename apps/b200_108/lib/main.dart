import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/expense_store.dart';

void main() {
  runApp(ExpenseTrackerApp(store: ExpenseStore()));
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF4F46E5);
    return MaterialApp(
      title: 'Bound b200_108',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: store),
    );
  }
}
