import 'package:flutter/material.dart';

import 'habit_scope.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  static const List<String> _weekdayLetters = [
    'M', 'T', 'W', 'T', 'F', 'S', 'S',
  ];

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final habits = store.habits;
    final scheme = Theme.of(context).colorScheme;

    final now = DateTime.now();
    final days = List<DateTime>.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day - (6 - i)),
    );

    if (habits.isEmpty) {
      return const Center(child: Text('Add a habit to see its history.'));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final habit in habits)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(habit.emoji, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(habit.name)),
                      Chip(
                        label: Text('🔥 ${store.streakFor(habit)}'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final day in days)
                        Column(
                          children: [
                            Text(
                              _weekdayLetters[day.weekday - 1],
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 4),
                            Icon(
                              habit.isDoneOn(day)
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: habit.isDoneOn(day)
                                  ? scheme.primary
                                  : scheme.outline,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
