import 'package:flutter/material.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatelessWidget {
  const StressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: const WorkoutLogPage(),
    );
  }
}

class WorkoutSet {
  const WorkoutSet({required this.reps, this.weight = 0});

  final int reps;
  final double weight;
}

class Exercise {
  Exercise({required this.name});

  final String name;
  final List<WorkoutSet> sets = [];

  int get totalReps => sets.fold(0, (sum, entry) => sum + entry.reps);
  double get totalVolume =>
      sets.fold(0.0, (sum, entry) => sum + entry.reps * entry.weight);
}

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = [];

  List<Exercise> get exercises => List.unmodifiable(_exercises);
  int get totalSets => _exercises.fold(0, (sum, e) => sum + e.sets.length);
  int get totalReps => _exercises.fold(0, (sum, e) => sum + e.totalReps);
  double get totalVolume =>
      _exercises.fold(0.0, (sum, e) => sum + e.totalVolume);

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    _exercises.remove(exercise);
    notifyListeners();
  }

  void addSet(Exercise exercise, WorkoutSet workoutSet) {
    exercise.sets.add(workoutSet);
    notifyListeners();
  }

  void removeSet(Exercise exercise, WorkoutSet workoutSet) {
    exercise.sets.remove(workoutSet);
    notifyListeners();
  }
}

String formatWeight(double weight) {
  return weight == weight.roundToDouble()
      ? weight.toStringAsFixed(0)
      : weight.toStringAsFixed(1);
}

Future<String?> promptForExerciseName(BuildContext context) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('New exercise'),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Exercise name',
          hintText: 'Bench press',
        ),
        onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
          child: const Text('Add'),
        ),
      ],
    ),
  );
}

Future<(int, double)?> promptForSet(BuildContext context) {
  final repsController = TextEditingController(text: '8');
  final weightController = TextEditingController();
  return showDialog<(int, double)>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Add set'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: repsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Reps'),
          ),
          TextField(
            controller: weightController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Weight in kg (optional)',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final reps = int.tryParse(repsController.text.trim());
            if (reps == null || reps <= 0) return;
            final weight =
                double.tryParse(weightController.text.trim()) ?? 0;
            Navigator.pop(dialogContext, (reps, weight));
          },
          child: const Text('Add'),
        ),
      ],
    ),
  );
}

class WorkoutLogPage extends StatefulWidget {
  const WorkoutLogPage({super.key});

  @override
  State<WorkoutLogPage> createState() => _WorkoutLogPageState();
}

class _WorkoutLogPageState extends State<WorkoutLogPage> {
  final WorkoutLog _log = WorkoutLog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Stress')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final name = await promptForExerciseName(context);
          if (name != null && name.isNotEmpty) _log.addExercise(name);
        },
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
      body: ListenableBuilder(
        listenable: _log,
        builder: (context, _) {
          if (_log.exercises.isEmpty) {
            return const Center(
              child: Text('No exercises yet. Tap + to add one.'),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Text(
                '${_log.exercises.length} exercises · '
                '${_log.totalSets} sets · '
                '${_log.totalReps} reps · '
                '${formatWeight(_log.totalVolume)} kg total volume',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              for (final exercise in _log.exercises)
                _ExerciseCard(exercise: exercise, log: _log),
            ],
          );
        },
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.exercise, required this.log});

  final Exercise exercise;
  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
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
                  tooltip: 'Add set',
                  icon: const Icon(Icons.fitness_center),
                  onPressed: () async {
                    final result = await promptForSet(context);
                    if (result != null) {
                      log.addSet(
                        exercise,
                        WorkoutSet(reps: result.$1, weight: result.$2),
                      );
                    }
                  },
                ),
                IconButton(
                  tooltip: 'Delete exercise',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => log.removeExercise(exercise),
                ),
              ],
            ),
            if (exercise.sets.isEmpty)
              Text('No sets logged yet.', style: theme.textTheme.bodySmall)
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in exercise.sets)
                    InputChip(
                      label: Text(
                        entry.weight == 0
                            ? '${entry.reps} reps'
                            : '${entry.reps} × '
                                '${formatWeight(entry.weight)} kg',
                      ),
                      onDeleted: () => log.removeSet(exercise, entry),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
