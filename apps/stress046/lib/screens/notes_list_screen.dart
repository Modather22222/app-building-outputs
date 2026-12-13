import 'package:flutter/material.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import 'add_note_screen.dart';

class NotesListScreen extends StatelessWidget {
  const NotesListScreen({super.key, required this.store});

  final NotesStore store;

  void _openAddNote(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => AddNoteScreen(store: store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddNote(context),
        tooltip: 'Add note',
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          final List<Note> notes = store.notes;
          if (notes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(Icons.sticky_note_2_outlined, size: 64),
                  SizedBox(height: 12),
                  Text('No notes yet'),
                  SizedBox(height: 4),
                  Text('Tap + to add your first note.'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: notes.length,
            itemBuilder: (BuildContext context, int index) {
              final Note note = notes[index];
              return ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(note.title),
                subtitle: note.body.isEmpty
                    ? null
                    : Text(
                        note.body,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete note',
                  onPressed: () => store.removeNote(note.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
