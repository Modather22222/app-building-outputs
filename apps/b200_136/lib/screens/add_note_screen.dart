import 'package:flutter/material.dart';

import '../state/notes_model.dart';

class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key, required this.model});

  final NotesModel model;

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    if (title.isEmpty && body.isEmpty) {
      return;
    }
    widget.model.addNote(title: title, body: body);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final canSave = Listenable.merge(<Listenable>[
      _titleController,
      _bodyController,
    ]);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add note'),
        actions: <Widget>[
          ListenableBuilder(
            listenable: canSave,
            builder: (BuildContext context, Widget? child) {
              final hasText = _titleController.text.trim().isNotEmpty ||
                  _bodyController.text.trim().isNotEmpty;
              return TextButton(
                onPressed: hasText ? _save : null,
                child: const Text('Save'),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                style: Theme.of(context).textTheme.titleLarge,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'Give your note a title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TextField(
                  controller: _bodyController,
                  textCapitalization: TextCapitalization.sentences,
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    labelText: 'Note',
                    hintText: 'Start writing…',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Save note'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
