import 'package:flutter/material.dart';

import 'models.dart';

void main() {
  runApp(const StressStress055App());
}

class StressStress055App extends StatelessWidget {
  const StressStress055App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress055',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const WorkoutLogPage(),
    );
  }
}

class WorkoutLogPage extends StatefulWidget {
  const WorkoutLogPage({super.key});

  @override
  State<WorkoutLogPage> createState() => _WorkoutLogPageState();
}

class _WorkoutLogPageState extends State<WorkoutLogPage> {
  final WorkoutLog _log = WorkoutLog();

  Future<void> _showAddExerciseDialog() async {
    final String? name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddExerciseDialog(),
    );
    if (name != null) _log.addExercise(name);
  }

  Future<void> _showAddSetDialog(Exercise exercise) async {
    final ExerciseSet? result = await showDialog<ExerciseSet>(
      context: context,
      builder: (_) => const _AddSetDialog(),
    );
    if (result != null) {
      _log.addSet(exercise.id, result.reps, result.weightKg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress stress055'),
        backgroundColor: colorScheme.surfaceContainerHighest,
      ),
      body: AnimatedBuilder(
        animation: _log,
        builder: (context, _) {
          final List<Exercise> exercises = _log.exercises;
          if (exercises.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fitness_center,
                      size: 64, color: colorScheme.outline),
                  const SizedBox(height: 12),
                  const Text('No exercises yet'),
                  const Text('Tap + to log your first exercise'),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              Card(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    '${exercises.length} exercises · ${_log.totalSets} sets',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              for (final Exercise exercise in exercises)
                _ExerciseCard(
                  exercise: exercise,
                  log: _log,
                  onAddSet: () => _showAddSetDialog(exercise),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddExerciseDialog,
        tooltip: 'Add exercise',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.log,
    required this.onAddSet,
  });

  final Exercise exercise;
  final WorkoutLog log;
  final VoidCallback onAddSet;

  String _formatWeight(double kg) {
    if (kg == kg.roundToDouble()) return '${kg.toInt()} kg';
    return '$kg kg';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Text(exercise.name),
        subtitle: Text('${exercise.sets.length} sets'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Add set',
              icon: const Icon(Icons.add_circle_outline),
              onPressed: onAddSet,
            ),
            IconButton(
              tooltip: 'Delete exercise',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => log.removeExercise(exercise.id),
            ),
          ],
        ),
        children: [
          if (exercise.sets.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No sets logged'),
            )
          else
            for (var i = 0; i < exercise.sets.length; i++)
              ListTile(
                key: ValueKey('set-${exercise.sets[i].id}'),
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(
                  '${exercise.sets[i].reps} reps × '
                  '${_formatWeight(exercise.sets[i].weightKg)}',
                ),
                trailing: IconButton(
                  tooltip: 'Remove set',
                  icon: const Icon(Icons.close),
                  onPressed: () => log.removeSet(exercise.id, exercise.sets[i].id),
                ),
              ),
        ],
      ),
    );
  }
}

class _AddExerciseDialog extends StatefulWidget {
  const _AddExerciseDialog();

  @override
  State<_AddExerciseDialog> createState() => _AddExerciseDialogState();
}

class _AddExerciseDialogState extends State<_AddExerciseDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New exercise'),
      content: TextField(
        autofocus: true,
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Exercise name',
          hintText: 'e.g. Deadlift',
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}

class _AddSetDialog extends StatefulWidget {
  const _AddSetDialog();

  @override
  State<_AddSetDialog> createState() => _AddSetDialogState();
}

class _AddSetDialogState extends State<_AddSetDialog> {
  final _repsController = TextEditingController();
  final _weightController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(ExerciseSet(
      id: 'dialog',
      reps: int.parse(_repsController.text),
      weightKg: double.parse(_weightController.text),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New set'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              autofocus: true,
              controller: _repsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Reps'),
              validator: (value) {
                final reps = int.tryParse(value ?? '');
                if (reps == null || reps <= 0) return 'Enter reps > 0';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                hintText: 'e.g. 60',
              ),
              validator: (value) {
                final weight = double.tryParse(value ?? '');
                if (weight == null || weight <= 0) return 'Enter weight > 0';
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Log set')),
      ],
    );
  }
}
