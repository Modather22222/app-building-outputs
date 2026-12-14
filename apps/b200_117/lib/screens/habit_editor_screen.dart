import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../models/habit_store.dart';

const List<String> _emojis = <String>[
  '💧',
  '📚',
  '🏃',
  '🧘',
  '🥗',
  '💪',
  '😴',
  '🎯',
  '🎸',
  '🧹',
  '🌱',
  '✍️',
  '☀️',
  '🚭',
  '💊',
  '🐶',
  '🧠',
  '🚲',
];

const List<Color> _palette = <Color>[
  Color(0xFF2E9E9B),
  Color(0xFF4A7DBF),
  Color(0xFF6C63FF),
  Color(0xFFDB5A8A),
  Color(0xFFF2994A),
  Color(0xFFC69A2B),
  Color(0xFF4C9A5B),
  Color(0xFFD45B4E),
  Color(0xFF5B6CC9),
  Color(0xFF8A5BBF),
];

Future<void> openHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => HabitEditorScreen(store: store, habit: habit),
    ),
  );
}

class HabitEditorScreen extends StatefulWidget {
  const HabitEditorScreen({super.key, required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitEditorScreen> createState() => _HabitEditorScreenState();
}

class _HabitEditorScreenState extends State<HabitEditorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _emoji;
  late Color _color;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojis.first;
    _color = widget.habit?.color ?? _palette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final String name = _nameController.text.trim();
    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!.id,
        name: name,
        emoji: _emoji,
        color: _color,
      );
    } else {
      widget.store.addHabit(name: name, emoji: _emoji, color: _color);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String previewName = _nameController.text.trim();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit habit' : 'New habit'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save' : 'Add'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _color.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            _emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                previewName.isEmpty
                                    ? 'Your new habit'
                                    : previewName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Small steps, every day',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Habit name',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    autofocus: !_isEditing,
                    maxLength: 40,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onFieldSubmitted: (_) => _save(),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Drink 8 glasses of water',
                      counterText: '',
                    ),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Give your habit a name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Pick an icon',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: <Widget>[
                      for (final String emoji in _emojis)
                        InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => setState(() => _emoji = emoji),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 52,
                            height: 52,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _emoji == emoji
                                  ? _color.withValues(alpha: 0.22)
                                  : scheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _emoji == emoji
                                    ? _color
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Pick a color',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: <Widget>[
                      for (final Color color in _palette)
                        GestureDetector(
                          onTap: () => setState(() => _color = color),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _color == color
                                    ? scheme.onSurface
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: _color == color
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: Icon(
                      _isEditing ? Icons.check_rounded : Icons.add_rounded,
                    ),
                    label: Text(
                      _isEditing ? 'Save changes' : 'Add to checklist',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
