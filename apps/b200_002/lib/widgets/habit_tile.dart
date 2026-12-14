import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  String get _streakLabel {
    if (streak <= 0) return 'Start today';
    if (streak == 1) return '1 day streak';
    return '$streak day streak';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = done ? scheme.onPrimaryContainer : scheme.onSurface;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 0,
      color: done ? scheme.primaryContainer : scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onToggle,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: scheme.surface,
          child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
        ),
        title: Text(
          habit.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: foreground,
            decoration: done ? TextDecoration.lineThrough : null,
            decorationColor: foreground,
          ),
        ),
        subtitle: Row(
          children: [
            Icon(
              Icons.local_fire_department_rounded,
              size: 16,
              color: streak > 0 ? Colors.deepOrange : scheme.outline,
            ),
            const SizedBox(width: 4),
            Text(
              _streakLabel,
              style: TextStyle(
                color: done ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: done,
              onChanged: (_) => onToggle(),
              shape: const CircleBorder(),
            ),
            IconButton(
              tooltip: 'Delete habit',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
