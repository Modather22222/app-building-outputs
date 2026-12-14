import 'package:flutter/material.dart';

import '../models.dart';
import '../workout_store.dart';
import '../widgets/name_dialog.dart';
import '../widgets/set_dialog.dart';

class WorkoutDetailScreen extends StatelessWidget {
  const WorkoutDetailScreen({
    super.key,
    required this.store,
    required this.workoutId,
  });

  final WorkoutStore store;
  final String workoutId;

  Future<void> _addExercise(BuildContext context, Workout workout) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const NameDialog(
        title: 'New exercise',
        hint: 'e.g. Squat',
        actionLabel: 'Add',
      ),
    );
    if (name != null && name.trim().isNotEmpty) {
      store.addExercise(workout.id, name);
    }
  }

  Future<void> _addSet(
    BuildContext context,
    Workout workout,
    Exercise exercise,
  ) async {
    final last = exercise.sets.isNotEmpty ? exercise.sets.last : null;
    final entry = await showDialog<SetEntry>(
      context: context,
      builder: (_) => SetDialog(
        initialReps: last?.reps ?? 10,
        initialWeight: last?.weight ?? 0,
      ),
    );
    if (entry != null) {
      store.addSet(
        workout.id,
        exercise.id,
        reps: entry.reps,
        weight: entry.weight,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final workout = store.workoutById(workoutId);
        if (workout == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This workout was deleted.')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(workout.name),
            actions: [
              IconButton(
                tooltip: 'Delete workout',
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  store.deleteWorkout(workout.id);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _WorkoutSummary(workout: workout),
              const SizedBox(height: 12),
              if (workout.exercises.isEmpty)
                const _ExercisesEmpty()
              else
                for (final exercise in workout.exercises)
                  _ExerciseCard(
                    exercise: exercise,
                    onAddSet: () => _addSet(context, workout, exercise),
                    onToggle: (index) =>
                        store.toggleSet(workout.id, exercise.id, index),
                    onDeleteSet: (index) =>
                        store.deleteSet(workout.id, exercise.id, index),
                    onDelete: () =>
                        store.deleteExercise(workout.id, exercise.id),
                  ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addExercise(context, workout),
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
        );
      },
    );
  }
}

class _WorkoutSummary extends StatelessWidget {
  const _WorkoutSummary({required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _Metric(value: '${workout.totalSets}', label: 'Sets'),
            _Metric(value: '${workout.totalReps}', label: 'Reps'),
            _Metric(
              value: '${workout.completedSets}/${workout.totalSets}',
              label: 'Done',
            ),
            _Metric(
              value: formatWeight(workout.totalVolume),
              label: 'Volume',
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onAddSet,
    required this.onToggle,
    required this.onDeleteSet,
    required this.onDelete,
  });

  final Exercise exercise;
  final VoidCallback onAddSet;
  final ValueChanged<int> onToggle;
  final ValueChanged<int> onDeleteSet;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              title: Text(
                exercise.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '${exercise.sets.length} sets · ${exercise.totalReps} reps',
              ),
              trailing: PopupMenuButton<String>(
                tooltip: 'Exercise options',
                onSelected: (value) {
                  if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Remove exercise'),
                  ),
                ],
              ),
            ),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(
                  'No sets yet. Add your first set below.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (var i = 0; i < exercise.sets.length; i++)
                _SetRow(
                  index: i,
                  set: exercise.sets[i],
                  onToggle: () => onToggle(i),
                  onDelete: () => onDeleteSet(i),
                ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAddSet,
                icon: const Icon(Icons.add),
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
    required this.onDelete,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completed = set.completed;
    final background = completed
        ? theme.colorScheme.primaryContainer.withValues(alpha: 0.55)
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      padding: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: completed ? 'Mark incomplete' : 'Mark complete',
            icon: Icon(
              completed ? Icons.check_circle : Icons.radio_button_unchecked,
              color: completed ? theme.colorScheme.primary : null,
            ),
            onPressed: onToggle,
          ),
          Expanded(
            child: Text(
              'Set ${index + 1}',
              style: theme.textTheme.titleSmall,
            ),
          ),
          Text(
            '${set.reps} reps',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 56,
            child: Text(
              set.weight > 0 ? '${formatWeight(set.weight)} kg' : 'BW',
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Delete set',
            icon: const Icon(Icons.close, size: 20),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _ExercisesEmpty extends StatelessWidget {
  const _ExercisesEmpty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          Icon(
            Icons.playlist_add,
            size: 56,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'No exercises yet',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap "Add exercise" to build this session.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
