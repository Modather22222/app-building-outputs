import 'package:flutter/material.dart';

import 'recipe.dart';

Future<void> showAddRecipeSheet(BuildContext context, RecipeBox box) {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final emojiController = TextEditingController(text: '🍽️');
  final descriptionController = TextEditingController();
  final ingredientsController = TextEditingController();
  final stepsController = TextEditingController();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('New recipe', style: Theme.of(sheetContext).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emojiController,
                  decoration: const InputDecoration(
                    labelText: 'Emoji',
                    border: OutlineInputBorder(),
                  ),
                  maxLength: 4,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    hintText: 'Grandma\u2019s apple pie',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Give the recipe a name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: ingredientsController,
                  decoration: const InputDecoration(
                    labelText: 'Ingredients',
                    hintText: 'One per line',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                  keyboardType: TextInputType.multiline,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: stepsController,
                  decoration: const InputDecoration(
                    labelText: 'Steps',
                    hintText: 'One per line',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                  keyboardType: TextInputType.multiline,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    final valid = formKey.currentState?.validate() ?? false;
                    if (!valid) return;
                    box.addRecipe(
                      title: titleController.text.trim(),
                      emoji: emojiController.text.trim(),
                      description: descriptionController.text.trim(),
                      ingredients: _lines(ingredientsController.text),
                      steps: _lines(stepsController.text),
                    );
                    Navigator.of(sheetContext).pop();
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Add recipe'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  ).whenComplete(() {
    titleController.dispose();
    emojiController.dispose();
    descriptionController.dispose();
    ingredientsController.dispose();
    stepsController.dispose();
  });
}

List<String> _lines(String text) {
  return text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
}
