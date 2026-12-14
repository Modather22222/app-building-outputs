import 'package:flutter/material.dart';

import '../state/recipe_box.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _minutes = TextEditingController(text: '20');
  final TextEditingController _servings = TextEditingController(text: '2');
  final TextEditingController _ingredients = TextEditingController();
  final TextEditingController _steps = TextEditingController();
  final TextEditingController _tags = TextEditingController();

  static const List<String> _emojis = <String>[
    '🍝', '🥞', '🍅', '🍛', '🫐', '🥗', '🍲', '🍜', '🌮', '🍰', '🥑', '🍞',
  ];

  String _emoji = '🍲';

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _minutes.dispose();
    _servings.dispose();
    _ingredients.dispose();
    _steps.dispose();
    _tags.dispose();
    super.dispose();
  }

  List<String> _lines(TextEditingController controller) {
    return controller.text
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final List<String> ingredients = _lines(_ingredients);
    final List<String> steps = _lines(_steps);
    if (ingredients.isEmpty || steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one ingredient and one step.'),
        ),
      );
      return;
    }
    widget.box.addRecipe(
      title: _title.text.trim(),
      description: _description.text.trim().isEmpty
          ? 'A homemade favorite.'
          : _description.text.trim(),
      emoji: _emoji,
      minutes: int.tryParse(_minutes.text.trim()) ?? 20,
      servings: int.tryParse(_servings.text.trim()) ?? 2,
      ingredients: ingredients,
      steps: steps,
      tags: _lines(_tags),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New recipe')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            Text(
              'Choose an icon',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojis.map((String emoji) {
                final bool selected = emoji == _emoji;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _emoji = emoji),
                  child: Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: selected
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      border: Border.all(
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 22)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Short description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    controller: _minutes,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      border: OutlineInputBorder(),
                    ),
                    validator: (String? value) {
                      final int? n = int.tryParse(value?.trim() ?? '');
                      if (n == null || n <= 0) return 'Invalid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _servings,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Servings',
                      border: OutlineInputBorder(),
                    ),
                    validator: (String? value) {
                      final int? n = int.tryParse(value?.trim() ?? '');
                      if (n == null || n <= 0) return 'Invalid';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingredients,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Ingredients',
                helperText: 'One ingredient per line',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _steps,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Steps',
                helperText: 'One step per line',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tags,
              decoration: const InputDecoration(
                labelText: 'Tags',
                helperText: 'Comma or new line separated',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save recipe'),
            ),
          ],
        ),
      ),
    );
  }
}
