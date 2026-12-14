import 'package:flutter/material.dart';

import '../state/workout_log.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stats = <(String, String)>[
      ('Exercises', '${log.totalExercises}'),
      ('Sets', '${log.completedSets}/${log.totalSets}'),
      ('Reps', '${log.totalReps}'),
      ('Volume', '${log.totalVolume.toStringAsFixed(0)} kg'),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Today's session", style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 28,
              runSpacing: 12,
              children: [
                for (final stat in stats)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stat.$2,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        stat.$1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
