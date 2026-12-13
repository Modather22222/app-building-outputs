import 'package:flutter/material.dart';

import 'habit_store.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatelessWidget {
  const StressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress017',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

const _emojiChoices = ['💧', '📖', '🏃', '🧘', '🍎', '😴', '✍️', '🎸'];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HabitStore _store = HabitStore();

  Future<void> _showAddDialog() async {
    final nameController = TextEditingController();
    var emoji = _emojiChoices.first;
    final saved = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('New habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Drink water',
                ),
                onSubmitted: (value) => Navigator.pop(
                  dialogContext,
                  (value.trim(), emoji),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final choice in _emojiChoices)
                    ChoiceChip(
                      label: Text(choice),
                      selected: emoji == choice,
                      onSelected: (_) =>
                          setDialogState(() => emoji = choice),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                (nameController.text.trim(), emoji),
              ),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (saved != null && saved.$1.isNotEmpty) {
      _store.addHabit(saved.$1, saved.$2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress stress017'),
        centerTitle: false,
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
          if (habits.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🌱', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text(
                    'No habits yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap + to start your daily checklist',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          }
          final done = _store.doneToday;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Today's checklist",
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '$done / ${habits.length}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: done / habits.length,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
              ),
              for (var i = 0; i < habits.length; i++)
                _HabitTile(
                  habit: habits[i],
                  streak: _store.streakOf(habits[i]),
                  onToggle: () => _store.toggleToday(habits[i].id),
                  onDismissed: () {
                    final removed = _store.removeHabit(habits[i].id);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('Deleted "${removed.name}"'),
                          action: SnackBarAction(
                            label: 'Undo',
                            onPressed: () => _store.insertHabit(i, removed),
                          ),
                        ),
                      );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.habit,
    required this.streak,
    required this.onToggle,
    required this.onDismissed,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final done = habit.isDoneOn(dayKey(DateTime.now()));
    final titleStyle = Theme.of(context).textTheme.bodyLarge;
    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) => onDismissed(),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          leading: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
          title: Text(
            habit.name,
            style: done
                ? titleStyle?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                  )
                : titleStyle,
          ),
          subtitle: Text(
            streak > 0 ? '🔥 $streak day streak' : 'Not done yet today',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          trailing: Checkbox(
            value: done,
            onChanged: (_) => onToggle(),
          ),
          onTap: onToggle,
        ),
      ),
    );
  }
}
