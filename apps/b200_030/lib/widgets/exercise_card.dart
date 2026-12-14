import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../models/workout_set.dart';

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.onToggleSet,
    required this.onAddSet,
    required this.onRemove,
  });

  final Exercise exercise;
  final ValueChanged<int> onToggleSet;
  final VoidCallback onAddSet;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    exercise.name,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  onPressed: onRemove,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              '${exercise.sets.length} sets · ${exercise.totalReps} reps',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < exercise.sets.length; i++)
                  _SetChip(
                    index: i,
                    set: exercise.sets[i],
                    onTap: () => onToggleSet(i),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: const Text('Set'),
                  onPressed: onAddSet,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SetChip extends StatelessWidget {
  const _SetChip({
    required this.index,
    required this.set,
    required this.onTap,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final weight = set.weight == set.weight.roundToDouble()
        ? set.weight.toStringAsFixed(0)
        : set.weight.toStringAsFixed(1);
    final detail =
        set.weight > 0 ? '${set.reps} × ${weight} kg' : '${set.reps} reps';
    return FilterChip(
      selected: set.completed,
      onSelected: (_) => onTap(),
      avatar: set.completed ? const Icon(Icons.check, size: 18) : null,
      label: Text('${index + 1}. $detail'),
    );
  }
}
