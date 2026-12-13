import 'package:flutter/material.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import 'add_note_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final NotesStore _store = NotesStore(
    seed: [
      Note(
        id: 'seed-1',
        title: 'Welcome',
        body: 'Tap the + button to add your first note.',
        createdAt: DateTime(2026, 1, 1, 9),
      ),
    ],
  );

  Future<void> _openAddNote() async {
    final result =
        await Navigator.of(context).push<({String title, String body})>(
      MaterialPageRoute(builder: (_) => const AddNoteScreen()),
    );
    if (!mounted || result == null) return;
    _store.addNote(title: result.title, body: result.body);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Saved "${result.title}"')));
  }

  void _confirmDelete(Note note) {
    _store.removeNote(note.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted "${note.title}"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add note',
        onPressed: _openAddNote,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final notes = _store.notes;
          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.note_alt_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No notes yet.\nTap + to add one.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return Dismissible(
                key: ValueKey(note.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Theme.of(context).colorScheme.errorContainer,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  child: const Icon(Icons.delete_outline),
                ),
                onDismissed: (_) => _confirmDelete(note),
                child: ListTile(
                  title: Text(note.title),
                  subtitle: note.body.isEmpty
                      ? null
                      : Text(
                          note.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                  trailing: Text(
                    '${note.createdAt.month}/${note.createdAt.day}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
