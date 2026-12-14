import 'package:flutter/material.dart';

class NewHabitDraft {
  const NewHabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

Future<NewHabitDraft?> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<NewHabitDraft>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _AddHabitSheet(),
  );
}

const List<String> _emojis = [
  '📚',
  '💧',
  '🏃',
  '🧘',
  '🥗',
  '😴',
  '✍️',
  '🎸',
  '🧹',
  '💰',
  '🌱',
  '☀️',
];

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet();

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  int _selectedEmoji = 0;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Please enter a habit name.');
      return;
    }
    Navigator.of(context).pop(
      NewHabitDraft(name: name, emoji: _emojis[_selectedEmoji]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'New habit',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Pick an icon and give it a short name.',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Stretch for 5 minutes',
              errorText: _error,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Icon',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_emojis.length, (index) {
              final selected = index == _selectedEmoji;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _selectedEmoji = index),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? scheme.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _emojis[index],
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text('Add habit'),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
