import 'package:flutter/material.dart';

import '../models/workout_entry.dart';
import '../state/workout_store.dart';
import 'add_workout_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          if (store.isEmpty) {
            return const _EmptyState();
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: <Widget>[
              _SummaryCard(store: store),
              const SizedBox(height: 8),
              ...store.entries.map(
                (entry) => _EntryCard(
                  entry: entry,
                  onDelete: () => store.remove(entry.id),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddWorkoutSheet(context, store),
        icon: const Icon(Icons.add),
        label: const Text('Log workout'),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Row(
          children: <Widget>[
            _Stat(
              value: '${store.entries.length}',
              label: store.entries.length == 1 ? 'Exercise' : 'Exercises',
            ),
            _Stat(value: '${store.totalSets}', label: 'Sets'),
            _Stat(value: '${store.totalReps}', label: 'Reps'),
            if (store.totalVolume > 0)
              _Stat(
                value: store.totalVolume.toStringAsFixed(0),
                label: 'Volume (kg)',
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(value, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, required this.onDelete});

  final WorkoutEntry entry;
  final VoidCallback onDelete;

  String get _details {
    final String base = '${entry.sets} sets × ${entry.reps} reps';
    if (entry.weight != null) {
      return '$base @ ${entry.weight!.toStringAsFixed(entry.weight! % 1 == 0 ? 0 : 1)} kg';
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          foregroundColor: theme.colorScheme.onPrimaryContainer,
          child: const Icon(Icons.fitness_center),
        ),
        title: Text(entry.exercise),
        subtitle: Text(_details),
        trailing: IconButton(
          tooltip: 'Delete',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.fitness_center,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('No workouts yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tap "Log workout" to record your first exercise, sets, and reps.',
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
