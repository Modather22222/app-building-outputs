import 'package:flutter/material.dart';

import 'habit.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatelessWidget {
  const StressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress057',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const HabitChecklistPage(),
    );
  }
}

class HabitChecklistPage extends StatefulWidget {
  const HabitChecklistPage({super.key});

  @override
  State<HabitChecklistPage> createState() => _HabitChecklistPageState();
}

class _HabitChecklistPageState extends State<HabitChecklistPage> {
  final HabitTracker _tracker = HabitTracker();

  Future<void> _showAddDialog() async {
    final controller = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New habit'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 60,
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Meditate 5 minutes',
          ),
          onSubmitted: (_) => Navigator.of(dialogContext).pop(true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (saved != true) {
      controller.dispose();
      return;
    }
    if (!mounted) {
      controller.dispose();
      return;
    }
    final error = _tracker.addHabit(controller.text);
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
    controller.dispose();
  }

  Future<void> _confirmDelete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('"${habit.name}" and its history will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _tracker.removeHabit(habit.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Daily Habits'),
      ),
      body: AnimatedBuilder(
        animation: _tracker,
        builder: (context, _) {
          final habits = _tracker.habits;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: _ProgressCard(
                  completed: _tracker.completedToday,
                  total: _tracker.totalToday,
                ),
              ),
              Expanded(
                child: habits.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: habits.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final habit = habits[index];
                          final streak = habit.currentStreak();
                          return CheckboxListTile(
                            value: habit.isDoneToday,
                            onChanged: (_) => _tracker.toggleToday(habit.id),
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              habit.name,
                              style: TextStyle(
                                decoration: habit.isDoneToday
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Text(
                              streak > 0
                                  ? '\u{1F525} $streak-day streak'
                                  : 'No streak yet',
                            ),
                            secondary: IconButton(
                              tooltip: 'Delete habit',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _confirmDelete(habit),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add habit',
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = total == 0 ? 0.0 : completed / total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Today', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '$completed of $total habits completed',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: total == 0 ? null : progress),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('\u{1F331}', style: theme.textTheme.displayLarge),
          const SizedBox(height: 12),
          Text('No habits yet', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Tap + to add your first habit',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
