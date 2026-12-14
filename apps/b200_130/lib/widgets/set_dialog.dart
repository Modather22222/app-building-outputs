import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

typedef SetEntry = ({int reps, double weight});

class SetDialog extends StatefulWidget {
  const SetDialog({
    super.key,
    this.initialReps = 10,
    this.initialWeight = 0,
  });

  final int initialReps;
  final double initialWeight;

  @override
  State<SetDialog> createState() => _SetDialogState();
}

class _SetDialogState extends State<SetDialog> {
  late final TextEditingController _repsController;
  late final TextEditingController _weightController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repsController = TextEditingController(text: '${widget.initialReps}');
    _weightController = TextEditingController(
      text: widget.initialWeight > 0
          ? _formatWeight(widget.initialWeight)
          : '',
    );
  }

  static String _formatWeight(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    final reps = int.tryParse(_repsController.text.trim());
    final weightText = _weightController.text.trim();
    final weight = weightText.isEmpty ? 0.0 : double.tryParse(weightText);
    if (reps == null || reps <= 0) {
      setState(() => _error = 'Enter a rep count greater than zero.');
      return;
    }
    if (weight == null || weight < 0) {
      setState(() => _error = 'Enter a valid weight, or leave blank for bodyweight.');
      return;
    }
    Navigator.of(context).pop<SetEntry>((reps: reps, weight: weight));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add set'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _repsController,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Reps',
                    hintText: '10',
                  ),
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _weightController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    hintText: 'optional',
                  ),
                  onSubmitted: (_) => _submit(),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
