import 'package:flutter/material.dart';

import 'models.dart';

void main() => runApp(const WorkoutLogApp());

class WorkoutLogApp extends StatelessWidget {
  const WorkoutLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Iron Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const WorkoutHomePage(),
    );
  }
}

class WorkoutHomePage extends StatefulWidget {
  const WorkoutHomePage({super.key});

  @override
  State<WorkoutHomePage> createState() => _WorkoutHomePageState();
}

class _WorkoutHomePageState extends State<WorkoutHomePage> {
  final WorkoutStore _store = WorkoutStore();

  void _showAddExerciseSheet() {
    final nameCtrl = TextEditingController();
    final repsCtrl = TextEditingController(text: '8');
    final weightCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16, 16, 16,
          16 + MediaQuery.of(sheetCtx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('New exercise',
                style: Theme.of(sheetCtx).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              key: const Key('exercise-name-field'),
              controller: nameCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Exercise name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: weightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg, optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: repsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Reps',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final reps = int.tryParse(repsCtrl.text) ?? 8;
                final weight = double.tryParse(weightCtrl.text);
                _store.addExercise(name, weightKg: weight, reps: reps);
                Navigator.of(sheetCtx).pop();
              },
              icon: const Icon(Icons.fitness_center),
              label: const Text('Add exercise'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _store.totalSets == 0
        ? 0.0
        : _store.completedSets / _store.totalSets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Iron Log'),
        centerTitle: false,
      ),
      body: _store.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.fitness_center, size: 64),
                  SizedBox(height: 12),
                  Text('No exercises yet'),
                  SizedBox(height: 4),
                  Text('Tap + to log your first set'),
                ],
              ),
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(children: [
                      Text(
                        '${_store.completedSets}/${_store.totalSets} sets done',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ]),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: LinearProgressIndicator(
                      key: const Key('progress-bar'),
                      value: progress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final exercise = _store.exercises[index];
                      return _ExerciseCard(
                        exercise: exercise,
                        onAddSet: () => _store.addSet(
                          exercise,
                          weightKg: exercise.sets.last.weightKg,
                          reps: exercise.sets.last.reps,
                        ),
                        onToggleSet: (set) =>
                            _store.toggleSet(exercise, set),
                        onRemoveSet: (set) =>
                            _store.removeSet(exercise, set),
                        onRemove: () => _store.removeExercise(exercise),
                      );
                    },
                    childCount: _store.exercises.length,
                  ),
                ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 96)),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        key: const Key('add-exercise-fab'),
        onPressed: _showAddExerciseSheet,
        tooltip: 'Add exercise',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onAddSet,
    required this.onToggleSet,
    required this.onRemoveSet,
    required this.onRemove,
  });

  final Exercise exercise;
  final VoidCallback onAddSet;
  final ValueChanged<ExerciseSet> onToggleSet;
  final ValueChanged<ExerciseSet> onRemoveSet;
  final VoidCallback onRemove;

  String _weightLabel(double? kg) =>
      kg == null ? 'BW' : '${kg % 1 == 0 ? kg.toStringAsFixed(0) : kg} kg';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              exercise.sets.isNotEmpty &&
                      exercise.sets.every((s) => s.done)
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: scheme.primary,
            ),
            title: Text(
              exercise.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(
              '${exercise.sets.length} set${exercise.sets.length == 1 ? '' : 's'}'
              ' · target ${_weightLabel(exercise.sets.last.weightKg)}'
              ' × ${exercise.sets.last.reps} reps',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Remove exercise',
              onPressed: onRemove,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
            child: Column(
              children: [
                for (var i = 0; i < exercise.sets.length; i++)
                  _SetTile(
                    index: i,
                    set: exercise.sets[i],
                    onToggle: () => onToggleSet(exercise.sets[i]),
                    onRemove: () => onRemoveSet(exercise.sets[i]),
                  ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onAddSet,
            icon: const Icon(Icons.add),
            label: const Text('Add set'),
          ),
        ],
      ),
    );
  }
}

class _SetTile extends StatelessWidget {
  const _SetTile({
    required this.index,
    required this.set,
    required this.onToggle,
    required this.onRemove,
  });

  final int index;
  final ExerciseSet set;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final weight = set.weightKg == null
        ? 'BW'
        : '${set.weightKg! % 1 == 0 ? set.weightKg!.toStringAsFixed(0) : set.weightKg!} kg';

    return ListTile(
      key: ValueKey('set-$index-${set.hashCode}'),
      dense: true,
      leading: Checkbox(
        value: set.done,
        onChanged: (_) => onToggle(),
      ),
      title: Text(
        'Set ${index + 1}  ·  $weight × ${set.reps} reps',
        style: set.done
            ? TextStyle(
                decoration: TextDecoration.lineThrough,
                color: scheme.outline,
              )
            : null,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.close, size: 18),
        tooltip: 'Delete set',
        onPressed: onRemove,
      ),
    );
  }
}
