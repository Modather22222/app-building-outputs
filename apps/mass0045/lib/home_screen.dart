import 'package:flutter/material.dart';

import 'workout_log.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WorkoutLog _log = WorkoutLog();

  Future<void> _addExercise() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const _ExerciseDialog(),
    );
    if (name != null) _log.addExercise(name);
  }

  Future<void> _addSet(Exercise exercise) async {
    final result = await showDialog<(int, double)>(
      context: context,
      builder: (context) => const _SetDialog(),
    );
    if (result != null) {
      _log.addSet(exercise.id, reps: result.$1, weight: result.$2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mass'),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('add_exercise_fab'),
        onPressed: _addExercise,
        tooltip: 'Add exercise',
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _log,
        builder: (context, _) {
          final progress =
              _log.totalSets == 0 ? null : _log.completedSets / _log.totalSets;
          return Column(
            children: [
              if (_log.exercises.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(value: progress),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${_log.completedSets}/${_log.totalSets} sets',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _log.isEmpty ? const _EmptyState() : _buildList(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: _log.exercises.length,
      itemBuilder: (context, index) {
        final exercise = _log.exercises[index];
        return _ExerciseCard(
          exercise: exercise,
          onAddSet: () => _addSet(exercise),
          onToggleSet: (i) => _log.toggleSet(exercise.id, i),
          onRemoveSet: (i) => _log.removeSet(exercise.id, i),
          onRemoveExercise: () => _log.removeExercise(exercise.id),
        );
      },
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onAddSet,
    required this.onToggleSet,
    required this.onRemoveSet,
    required this.onRemoveExercise,
  });

  final Exercise exercise;
  final VoidCallback onAddSet;
  final ValueChanged<int> onToggleSet;
  final ValueChanged<int> onRemoveSet;
  final VoidCallback onRemoveExercise;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Text(exercise.name),
        subtitle: Text(
          '${exercise.completedSets}/${exercise.sets.length} sets done'
          ' · ${exercise.totalReps} reps',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete exercise',
          onPressed: onRemoveExercise,
        ),
        children: [
          if (exercise.sets.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'No sets logged yet.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            )
          else
            for (var i = 0; i < exercise.sets.length; i++)
              _SetTile(
                index: i,
                workoutSet: exercise.sets[i],
                onToggle: () => onToggleSet(i),
                onRemove: () => onRemoveSet(i),
              ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: OutlinedButton.icon(
              onPressed: onAddSet,
              icon: const Icon(Icons.fitness_center),
              label: const Text('Add set'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetTile extends StatelessWidget {
  const _SetTile({
    required this.index,
    required this.workoutSet,
    required this.onToggle,
    required this.onRemove,
  });

  final int index;
  final WorkoutSet workoutSet;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final weightLabel =
        workoutSet.weight > 0 ? ' @ ${_formatWeight(workoutSet.weight)} kg' : '';
    return CheckboxListTile(
      dense: true,
      value: workoutSet.done,
      onChanged: (_) => onToggle(),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        'Set ${index + 1} · ${workoutSet.reps} reps$weightLabel',
        style: TextStyle(
          decoration:
              workoutSet.done ? TextDecoration.lineThrough : null,
          color: workoutSet.done ? scheme.onSurfaceVariant : null,
        ),
      ),
      secondary: IconButton(
        icon: const Icon(Icons.close, size: 20),
        tooltip: 'Remove set',
        onPressed: onRemove,
      ),
    );
  }

  String _formatWeight(double weight) => weight.truncateToDouble() == weight
      ? weight.toInt().toString()
      : weight.toStringAsFixed(1);
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      key: const Key('empty_state'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.fitness_center,
            size: 64,
            color: theme.colorScheme.primary.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 12),
          Text(
            'No exercises yet',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap + to start logging sets and reps.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _ExerciseDialog extends StatefulWidget {
  const _ExerciseDialog();

  @override
  State<_ExerciseDialog> createState() => _ExerciseDialogState();
}

class _ExerciseDialogState extends State<_ExerciseDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New exercise'),
      content: TextField(
        key: const Key('exercise_name_field'),
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Exercise name',
          hintText: 'e.g. Bench press',
        ),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('create_exercise_button'),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _SetDialog extends StatefulWidget {
  const _SetDialog();

  @override
  State<_SetDialog> createState() => _SetDialogState();
}

class _SetDialogState extends State<_SetDialog> {
  final _formKey = GlobalKey<FormState>();
  final _repsController = TextEditingController();
  final _weightController = TextEditingController();

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final reps = int.tryParse(_repsController.text.trim()) ?? 0;
    final weight =
        double.tryParse(_weightController.text.trim().replaceAll(',', '.')) ??
            0;
    Navigator.of(context).pop((reps, weight));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log a set'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('reps_field'),
              controller: _repsController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Reps',
                hintText: 'e.g. 8',
              ),
              validator: (value) =>
                  (int.tryParse(value ?? '') ?? 0) <= 0 ? 'Enter reps' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('weight_field'),
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Weight (kg, optional)',
                hintText: 'e.g. 60',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save_set_button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
