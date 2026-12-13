import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../state/workout_store.dart';

/// Create/edit screen. Changes are kept locally via [setState] and committed
/// to the [WorkoutStore] when the user saves.
class WorkoutEditor extends StatefulWidget {
  const WorkoutEditor({super.key, required this.workout, required this.isNew});

  final Workout workout;
  final bool isNew;

  @override
  State<WorkoutEditor> createState() => _WorkoutEditorState();
}

class _WorkoutEditorState extends State<WorkoutEditor> {
  late final TextEditingController _name =
      TextEditingController(text: widget.workout.exercise);
  late List<SetEntry> _sets = widget.workout.sets.isEmpty
      ? [const SetEntry(reps: 10)]
      : List.of(widget.workout.sets);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final store = StoreScope.of(context);
    final name = _name.text.trim().isEmpty ? 'Untitled' : _name.text.trim();
    final updated =
        widget.workout.copyWith(exercise: name, sets: List.of(_sets));
    if (widget.isNew) {
      store.addWorkout(updated);
    } else {
      store.updateWorkout(updated);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? 'New workout' : 'Edit workout'),
        actions: [
          IconButton(
            tooltip: 'Save',
            icon: const Icon(Icons.check),
            onPressed: _save,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Exercise',
              hintText: 'e.g. Bench press',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.fitness_center),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _sets.length; i++) _buildSetCard(i),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => setState(() => _sets.add(const SetEntry(reps: 10))),
            icon: const Icon(Icons.add),
            label: const Text('Add set'),
          ),
        ],
      ),
    );
  }

  Widget _buildSetCard(int index) {
    final set = _sets[index];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    'Set ${index + 1}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Remove set',
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _sets.removeAt(index)),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _NumStepper(
                  label: 'Reps',
                  value: set.reps.toDouble(),
                  step: 1,
                  min: 1,
                  max: 999,
                  onChanged: (value) => setState(
                    () => _sets[index] = set.copyWith(reps: value.round()),
                  ),
                ),
                _NumStepper(
                  label: 'Weight',
                  value: set.weightKg,
                  step: 2.5,
                  min: 0,
                  max: 1000,
                  suffix: ' kg',
                  onChanged: (value) => setState(
                    () => _sets[index] = set.copyWith(weightKg: value),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NumStepper extends StatelessWidget {
  const _NumStepper({
    required this.label,
    required this.value,
    required this.step,
    required this.min,
    required this.max,
    required this.onChanged,
    this.suffix = '',
  });

  final String label;
  final double value;
  final double step;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Decrease $label',
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: value <= min ? null : () => onChanged(value - step),
        ),
        SizedBox(
          width: 104,
          child: Text(
            '$label: ${formatKg(value)}$suffix',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        IconButton(
          tooltip: 'Increase $label',
          icon: const Icon(Icons.add_circle_outline),
          onPressed: value >= max ? null : () => onChanged(value + step),
        ),
      ],
    );
  }
}
