import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../state/workout_log.dart';
import '../widgets/add_exercise_dialog.dart';
import '../widgets/exercise_card.dart';
import '../widgets/summary_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WorkoutLog _log = WorkoutLog();

  Future<void> _openAddDialog() async {
    final data = await showDialog<NewExerciseData>(
      context: context,
      builder: (_) => const AddExerciseDialog(),
    );
    if (data == null) {
      return;
    }
    _log.addExercise(
      name: data.name,
      sets: data.sets,
      reps: data.reps,
      weight: data.weight,
    );
  }

  Future<void> _confirmClear() async {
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
    if (confirmed ?? false) {
      _log.clearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
        actions: [
          ListenableBuilder(
            listenable: _log,
            builder: (context, _) {
              if (_log.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: 'Clear workout',
                onPressed: _confirmClear,
                icon: const Icon(Icons.delete_sweep_outlined),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
      body: ListenableBuilder(
        listenable: _log,
        builder: (context, _) {
          if (_log.isEmpty) {
            return _EmptyState(onAdd: _openAddDialog);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              SummaryCard(log: _log),
              const SizedBox(height: 16),
              for (final Exercise exercise in _log.exercises)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ExerciseCard(
                    exercise: exercise,
                    onToggleSet: (index) =>
                        _log.toggleSet(exercise.id, index),
                    onAddSet: () => _log.addSet(exercise.id),
                    onRemove: () => _log.removeExercise(exercise.id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('No exercises yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Log your first lift to start tracking sets and reps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
