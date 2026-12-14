import 'package:flutter/material.dart';

import '../models/workout_log.dart';
import '../widgets/add_exercise_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.log});

  final WorkoutLog log;

  Future<void> _openAddSheet(BuildContext context) async {
    final result = await showModalBottomSheet<AddExerciseResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const AddExerciseSheet(),
    );
    if (result == null) return;
    log.addExercise(
      name: result.name,
      setCount: result.sets,
      reps: result.reps,
      weight: result.weight,
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear workout?'),
        content: const Text('This removes every exercise from the log.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      log.clearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: log,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: [
              if (!log.isEmpty)
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'clear') {
                      _confirmClear(context);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'clear',
                      child: Text('Clear workout'),
                    ),
                  ],
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
          body: log.isEmpty
              ? const _EmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: log.exercises.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _StatsCard(log: log);
                    }
                    final exercise = log.exercises[index - 1];
                    return _ExerciseCard(log: log, exercise: exercise);
                  },
                ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No exercises yet',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Add exercise" to log your first sets and reps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
        child: Row(
          children: [
            _Stat(label: 'Exercises', value: '${log.exercises.length}'),
            _Stat(
              label: 'Sets done',
              value: '${log.completedSets}/${log.totalSets}',
            ),
            _Stat(
              label: 'Volume',
              value: '${log.totalVolume.toStringAsFixed(0)} kg',
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.log, required this.exercise});

  final WorkoutLog log;
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${exercise.sets.length} sets · '
                        '${exercise.completedSets} done',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => log.removeExercise(exercise),
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remove exercise',
                ),
              ],
            ),
            const Divider(height: 20),
            for (var i = 0; i < exercise.sets.length; i++)
              _SetRow(
                index: i,
                set: exercise.sets[i],
                onToggle: () => log.toggleSet(exercise, i),
              ),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: TextButton.icon(
                onPressed: () => log.addSet(exercise),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add set'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.index,
    required this.set,
    required this.onToggle,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = set.completed;
    final textColor = done
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.onSurface;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 22,
              color: done
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
            ),
            const SizedBox(width: 12),
            Text(
              'Set ${index + 1}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: textColor,
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
            const Spacer(),
            Text(
              '${set.reps} reps',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: textColor,
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
            SizedBox(
              width: 76,
              child: Text(
                '${_formatWeight(set.weight)} kg',
                textAlign: TextAlign.right,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: textColor,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatWeight(double weight) {
  return weight == weight.roundToDouble()
      ? weight.toStringAsFixed(0)
      : weight.toStringAsFixed(1);
}
