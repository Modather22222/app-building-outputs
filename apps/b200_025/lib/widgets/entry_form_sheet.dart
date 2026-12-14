import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/workout_entry.dart';

class EntryFormSheet extends StatefulWidget {
  const EntryFormSheet({super.key, this.existing});

  final WorkoutEntry? existing;

  @override
  State<EntryFormSheet> createState() => _EntryFormSheetState();
}

class _EntryFormSheetState extends State<EntryFormSheet> {
  static const List<String> _suggestions = [
    'Bench Press',
    'Back Squat',
    'Deadlift',
    'Overhead Press',
    'Pull-Up',
    'Barbell Row',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _weightController;
  late int _sets;
  late int _reps;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.exercise ?? '');
    _weightController = TextEditingController(
      text: existing == null || !existing.hasWeight
          ? ''
          : _formatNumber(existing.weightKg),
    );
    _sets = existing?.sets ?? 3;
    _reps = existing?.reps ?? 10;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final weight = double.tryParse(
          _weightController.text.trim().replaceAll(',', '.'),
        ) ??
        0;
    final now = DateTime.now();
    final entry = WorkoutEntry(
      id: widget.existing?.id ?? now.microsecondsSinceEpoch.toString(),
      exercise: _nameController.text.trim(),
      sets: _sets,
      reps: _reps,
      weightKg: weight,
      loggedAt: widget.existing?.loggedAt ?? now,
    );
    Navigator.of(context).pop(entry);
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit exercise' : 'Log an exercise',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                autofocus: !_isEditing,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Exercise name',
                  hintText: 'e.g. Bench Press',
                  prefixIcon: Icon(Icons.fitness_center),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an exercise name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 2,
                children: [
                  for (final suggestion in _suggestions)
                    ActionChip(
                      label: Text(suggestion),
                      onPressed: () {
                        setState(() {
                          _nameController.text = suggestion;
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 18),
              _StepperRow(
                icon: Icons.layers_outlined,
                label: 'Sets',
                value: _sets,
                min: 1,
                max: 20,
                onChanged: (value) => setState(() => _sets = value),
              ),
              const Divider(height: 24),
              _StepperRow(
                icon: Icons.repeat,
                label: 'Reps per set',
                value: _reps,
                min: 1,
                max: 100,
                onChanged: (value) => setState(() => _reps = value),
              ),
              const Divider(height: 24),
              TextFormField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Weight per set',
                  hintText: 'Leave empty for bodyweight',
                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                  suffixText: 'kg',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return null;
                  }
                  final parsed =
                      double.tryParse(text.replaceAll(',', '.'));
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid weight';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Text(
                '$_sets sets x $_reps reps = ${_sets * _reps} total reps',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: Icon(_isEditing ? Icons.check : Icons.add),
                label: Text(_isEditing ? 'Save changes' : 'Add to log'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton.filledTonal(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          tooltip: 'Decrease $label',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.remove, size: 20),
        ),
        SizedBox(
          width: 48,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton.filledTonal(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          tooltip: 'Increase $label',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.add, size: 20),
        ),
      ],
    );
  }
}
