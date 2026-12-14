import 'package:flutter/material.dart';

class AddExerciseResult {
  const AddExerciseResult({
    required this.name,
    required this.sets,
    required this.reps,
    required this.weight,
  });

  final String name;
  final int sets;
  final int reps;
  final double weight;
}

class AddExerciseSheet extends StatefulWidget {
  const AddExerciseSheet({super.key});

  @override
  State<AddExerciseSheet> createState() => _AddExerciseSheetState();
}

class _AddExerciseSheetState extends State<AddExerciseSheet> {
  final TextEditingController _nameController = TextEditingController();

  int _sets = 3;
  int _reps = 10;
  double _weight = 20;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give the exercise a name');
      return;
    }
    Navigator.of(context).pop(
      AddExerciseResult(name: name, sets: _sets, reps: _reps, weight: _weight),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Log exercise', style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onChanged: (_) {
                  if (_error != null) {
                    setState(() => _error = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Exercise name',
                  hintText: 'e.g. Bench press',
                  errorText: _error,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              _CounterRow(
                label: 'Sets',
                value: '$_sets',
                onDecrease: _sets > 1 ? () => setState(() => _sets--) : null,
                onIncrease: _sets < 20 ? () => setState(() => _sets++) : null,
              ),
              _CounterRow(
                label: 'Reps per set',
                value: '$_reps',
                onDecrease: _reps > 1 ? () => setState(() => _reps--) : null,
                onIncrease:
                    _reps < 100 ? () => setState(() => _reps++) : null,
              ),
              _CounterRow(
                label: 'Weight',
                value: '${_formatWeight(_weight)} kg',
                onDecrease: _weight > 0
                    ? () => setState(
                          () => _weight =
                              (_weight - 2.5).clamp(0, 500).toDouble(),
                        )
                    : null,
                onIncrease: _weight < 500
                    ? () => setState(
                          () => _weight =
                              (_weight + 2.5).clamp(0, 500).toDouble(),
                        )
                    : null,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check),
                  label: const Text('Add exercise'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.label,
    required this.value,
    this.onDecrease,
    this.onIncrease,
  });

  final String label;
  final String value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.bodyLarge),
          ),
          IconButton.outlined(
            onPressed: onDecrease,
            icon: const Icon(Icons.remove),
            visualDensity: VisualDensity.compact,
            tooltip: 'Decrease $label',
          ),
          SizedBox(
            width: 84,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
          IconButton.outlined(
            onPressed: onIncrease,
            icon: const Icon(Icons.add),
            visualDensity: VisualDensity.compact,
            tooltip: 'Increase $label',
          ),
        ],
      ),
    );
  }
}

String _formatWeight(double weight) {
  return weight == weight.roundToDouble()
      ? weight.toStringAsFixed(0)
      : weight.toStringAsFixed(1);
}
