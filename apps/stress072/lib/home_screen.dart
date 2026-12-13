import 'package:flutter/material.dart';

import 'habit_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HabitStore _store = HabitStore();

  Future<void> _showAddDialog() async {
    final controller = TextEditingController();
    final added = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New habit'),
        content: TextField(
          autofocus: true,
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Meditate 5 minutes',
          ),
          onSubmitted: (_) => Navigator.of(context).pop(true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (added ?? false) _store.addHabit(controller.text);
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress stress072'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        tooltip: 'Add habit',
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final habits = _store.habits;
          final total = habits.length;
          final done = _store.completedToday;
          if (total == 0) {
            return const Center(
              child: Text(
                'No habits yet.\nTap + to add your first one!',
                textAlign: TextAlign.center,
              ),
            );
          }
          return Column(
            children: [
              Card(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                color: colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Today', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text('$done of $total completed'),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: done / total,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: habits.length,
                  itemBuilder: (context, index) {
                    final habit = habits[index];
                    final streak = habit.streak;
                    return ListTile(
                      leading: Checkbox(
                        value: habit.isDoneToday,
                        onChanged: (_) => _store.toggleToday(habit),
                      ),
                      title: Text(
                        habit.name,
                        style: habit.isDoneToday
                            ? const TextStyle(decoration: TextDecoration.lineThrough)
                            : null,
                      ),
                      subtitle: Text(
                        streak > 0 ? '🔥 $streak-day streak' : 'Not done yet today',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete habit',
                        onPressed: () => _store.removeHabit(habit),
                      ),
                      onTap: () => _store.toggleToday(habit),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
