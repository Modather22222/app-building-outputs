import 'package:flutter/material.dart';

import 'state/habit_store.dart';
import 'ui/add_habit_sheet.dart';
import 'ui/habit_scope.dart';
import 'ui/history_page.dart';
import 'ui/today_page.dart';

void main() {
  runApp(const MassApp());
}

class MassApp extends StatefulWidget {
  const MassApp({super.key});

  @override
  State<MassApp> createState() => _MassAppState();
}

class _MassAppState extends State<MassApp> {
  final HabitStore _store = HabitStore();

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      store: _store,
      child: MaterialApp(
        title: 'Mass',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: Brightness.dark,
          ),
        ),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_tab == 0 ? 'Mass' : 'History')),
      body: IndexedStack(
        index: _tab,
        children: const [TodayPage(), HistoryPage()],
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton(
              onPressed: _showAddSheet,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'History',
          ),
        ],
      ),
    );
  }

  Future<void> _showAddSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => const AddHabitSheet(),
    );
  }
}
