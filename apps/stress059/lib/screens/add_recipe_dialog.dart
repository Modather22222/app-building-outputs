import 'package:flutter/material.dart';

import '../models/recipe.dart';

/// Shows a dialog that collects a new recipe and pops with it.
/// Returns null when the user cancels.
Future<Recipe?> showAddRecipeDialog(BuildContext context) {
  return showDialog<Recipe>(
    context: context,
    builder: (_) => const _AddRecipeDialog(),
  );
}

class _AddRecipeDialog extends StatefulWidget {
  const _AddRecipeDialog();

  @override
  State<_AddRecipeDialog> createState() => _AddRecipeDialogState();
}

class _AddRecipeDialogState extends State<_AddRecipeDialog> {
  final _titleController = TextEditingController();
  final _emojiController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();

  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _emojiController.dispose();
    _descriptionController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Please enter a title.');
      return;
    }

    final emoji = _emojiController.text.trim();
    final ingredients = _ingredientsController.text
        .split(',')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final steps = _stepsController.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    Navigator.of(context).pop(
      Recipe(
        id: 'user-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        emoji: emoji.isEmpty ? '🍽️' : emoji,
        description: _descriptionController.text.trim(),
        ingredients: ingredients,
        steps: steps,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New recipe'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _emojiController,
              decoration: const InputDecoration(
                labelText: 'Emoji (optional)',
                hintText: '🍽️',
              ),
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
            TextField(
              controller: _ingredientsController,
              decoration: const InputDecoration(
                labelText: 'Ingredients (comma separated)',
              ),
              minLines: 2,
              maxLines: 4,
            ),
            TextField(
              controller: _stepsController,
              decoration: const InputDecoration(
                labelText: 'Steps (one per line)',
              ),
              minLines: 3,
              maxLines: 6,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
