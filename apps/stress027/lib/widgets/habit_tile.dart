import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final done = habit.isDoneOn(DateTime.now());
    final streak = habit.currentStreak();

    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: colorScheme.errorContainer,
        child: Icon(Icons.delete_outline, color: colorScheme.onErrorContainer),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: ListTile(
          leading: Text(habit.emoji, style: const TextStyle(fontSize: 28)),
          title: Text(
            habit.name,
            style: TextStyle(
              decoration: done ? TextDecoration.lineThrough : null,
              color: done ? colorScheme.outline : null,
            ),
          ),
          subtitle: Text(
            streak > 0 ? '🔥 $streak day streak' : 'No streak yet — start today',
          ),
          trailing: Checkbox(value: done, onChanged: (_) => onToggle()),
          onTap: onToggle,
        ),
      ),
    );
  }
}
