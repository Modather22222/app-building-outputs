import 'package:flutter/material.dart';

import 'workout_log.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatelessWidget {
  const StressApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF00897B);
    return MaterialApp(
      title: 'Stress stress030',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: seedColor),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: seedColor,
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

  Future<void> _addExercise() async {
    final name = await _promptExercise(context);
    if (name == null) return;
    _log.addExercise(name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stress stress030')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-exercise-fab'),
        onPressed: _addExercise,
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
      body: AnimatedBuilder(
        animation: _log,
        builder: (context, _) {
          if (_log.exercises.isEmpty) {
            return const _EmptyState();
          }
          return _WorkoutView(log: _log);
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.fitness_center,
            size: 64,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          const Text('No exercises yet'),
          const SizedBox(height: 4),
          Text(
            'Tap "Add exercise" to start logging sets and reps.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _WorkoutView extends StatelessWidget {
  const _WorkoutView({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = log.totalSets;
    final done = log.doneSets;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$done of $total sets completed',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              Text(
                '${log.exercises.length} exercises',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        LinearProgressIndicator(
          value: total == 0 ? null : done / total,
          minHeight: 4,
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: log.exercises.length,
            itemBuilder: (context, index) {
              return _ExerciseCard(
                log: log,
                exercise: log.exercises[index],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.log, required this.exercise});

  final WorkoutLog log;
  final Exercise exercise;

  Future<void> _addSet(BuildContext context) async {
    final result = await _promptSet(context);
    if (result == null) return;
    log.addSet(exercise, result.$1, result.$2);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 6, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      exercise.name,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete exercise',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => log.removeExercise(exercise),
                  ),
                ],
              ),
            ),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  'No sets yet — add one below.',
                  style: theme.textTheme.bodySmall,
                ),
              )
            else
              for (var i = 0; i < exercise.sets.length; i++)
                _SetTile(
                  log: log,
                  exercise: exercise,
                  index: i,
                ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
              child: TextButton.icon(
                onPressed: () => _addSet(context),
                icon: const Icon(Icons.fitness_center),
                label: const Text('Add set'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetTile extends StatelessWidget {
  const _SetTile({
    required this.log,
    required this.exercise,
    required this.index,
  });

  final WorkoutLog log;
  final Exercise exercise;
  final int index;

  @override
  Widget build(BuildContext context) {
    final exerciseSet = exercise.sets[index];
    final weight = exerciseSet.weightKg;
    final detail = StringBuffer('${exerciseSet.reps} reps');
    if (weight != null) {
      final shown =
          weight % 1 == 0 ? weight.toStringAsFixed(0) : weight.toStringAsFixed(1);
      detail.write(' @ $shown kg');
    }
    return CheckboxListTile(
      value: exerciseSet.done,
      onChanged: (_) => log.toggleSet(exercise, exerciseSet),
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
      title: Text('Set ${index + 1}'),
      subtitle: Text(detail.toString()),
      secondary: IconButton(
        tooltip: 'Remove set',
        icon: const Icon(Icons.close),
        onPressed: () => log.removeSet(exercise, exerciseSet),
      ),
    );
  }
}

Future<String?> _promptExercise(BuildContext context) {
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('New exercise'),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Exercise name',
            hintText: 'e.g. Bench press',
          ),
          validator: (value) =>
              value == null || value.trim().isEmpty ? 'Enter a name' : null,
          onFieldSubmitted: (value) {
            if (formKey.currentState!.validate()) {
              Navigator.pop(context, value);
            }
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(context, controller.text);
            }
          },
          child: const Text('Add'),
        ),
      ],
    ),
  );
}

Future<(int, double?)?> _promptSet(BuildContext context) {
  final repsController = TextEditingController();
  final weightController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  return showDialog<(int, double?)>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Add set'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: repsController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Reps'),
              validator: (value) {
                final reps = int.tryParse(value ?? '');
                if (reps == null || reps < 1) return 'Enter reps (1 or more)';
                return null;
              },
            ),
            TextFormField(
              controller: weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Weight (kg, optional)',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                if (double.tryParse(value.trim()) == null) {
                  return 'Enter a valid weight';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(
                context,
                (
                  int.parse(repsController.text.trim()),
                  double.tryParse(weightController.text.trim()),
                ),
              );
            }
          },
          child: const Text('Add'),
        ),
      ],
    ),
  );
}
