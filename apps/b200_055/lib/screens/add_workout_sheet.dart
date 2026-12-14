import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/workout_store.dart';

Future<void> showAddWorkoutSheet(BuildContext context, WorkoutStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _AddWorkoutSheet(store: store),
  );
}

class _AddWorkoutSheet extends StatefulWidget {
  const _AddWorkoutSheet({required this.store});

  final WorkoutStore store;

  @override
  State<_AddWorkoutSheet> createState() => _AddWorkoutSheetState();
}

class _AddWorkoutSheetState extends State<_AddWorkoutSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _exercise = TextEditingController();
  final TextEditingController _sets = TextEditingController(text: '3');
  final TextEditingController _reps = TextEditingController(text: '10');
  final TextEditingController _weight = TextEditingController();

  @override
  void dispose() {
    _exercise.dispose();
    _sets.dispose();
    _reps.dispose();
    _weight.dispose();
    super.dispose();
  }

  String? _validateExercise(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter an exercise name';
    }
    return null;
  }

  String? _validatePositiveInt(String? value) {
    final int? parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 1) {
      return 'Use a whole number of 1 or more';
    }
    return null;
  }

  String? _validateOptionalWeight(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }
    final double? parsed = double.tryParse(text);
    if (parsed == null || parsed <= 0) {
      return 'Use a positive weight or leave blank';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final String weightText = _weight.text.trim();
    widget.store.add(
      exercise: _exercise.text.trim(),
      sets: int.parse(_sets.text.trim()),
      reps: int.parse(_reps.text.trim()),
      weight: weightText.isEmpty ? null : double.parse(weightText),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 4,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Log a workout', style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('exercise-field'),
                controller: _exercise,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Exercise',
                  hintText: 'e.g. Bench Press',
                  border: OutlineInputBorder(),
                ),
                validator: _validateExercise,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      key: const Key('sets-field'),
                      controller: _sets,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Sets',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validatePositiveInt,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      key: const Key('reps-field'),
                      controller: _reps,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Reps',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validatePositiveInt,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('weight-field'),
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Weight (kg, optional)',
                  border: OutlineInputBorder(),
                ),
                validator: _validateOptionalWeight,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
