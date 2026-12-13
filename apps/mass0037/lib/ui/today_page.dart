import 'package:flutter/material.dart';

import '../models/habit.dart';
import 'habit_scope.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);

    if (store.habits.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌱', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No habits yet',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Tap + to start your daily checklist.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Today's checklist",
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${store.doneTodayCount} of ${store.totalCount} done',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: store.todayProgress),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: store.habits.length,
            itemBuilder: (context, index) =>
                _HabitTile(habit: store.habits[index]),
          ),
        ),
      ],
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final done = habit.isDoneOn(DateTime.now());
    final streak = store.streakFor(habit);

    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: scheme.errorContainer,
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      confirmDismiss: (direction) async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete habit?'),
            content: Text('"${habit.name}" will be removed.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        return confirmed ?? false;
      },
      onDismissed: (_) => store.removeHabit(habit.id),
      child: ListTile(
        leading: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
        title: Text(
          habit.name,
          style: TextStyle(
            decoration: done ? TextDecoration.lineThrough : null,
            color: done ? scheme.onSurface.withValues(alpha: 0.5) : null,
          ),
        ),
        subtitle: streak > 0
            ? Text('🔥 $streak day streak',
                style: const TextStyle(fontSize: 12))
            : null,
        trailing: Checkbox(
          value: done,
          onChanged: (_) => store.toggleToday(habit.id),
        ),
        onTap: () => store.toggleToday(habit.id),
      ),
    );
  }
}
