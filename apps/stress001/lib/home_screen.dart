import 'package:flutter/material.dart';

import 'add_note_screen.dart';
import 'note.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final NotesStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      floatingActionButton: FloatingActionButton(
        key: const Key('add_note_fab'),
        onPressed: () => AddNoteScreen.open(context, store),
        tooltip: 'Add note',
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, _) {
          if (store.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.sticky_note_2_outlined, size: 48),
                  SizedBox(height: 12),
                  Text('No notes yet'),
                  Text('Tap + to add your first note.'),
                ],
              ),
            );
          }
          return ListView.builder(
            key: const Key('notes_list'),
            itemCount: store.notes.length,
            itemBuilder: (BuildContext context, int index) {
              final Note note = store.notes[index];
              return Dismissible(
                key: ValueKey<String>(note.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Theme.of(context).colorScheme.errorContainer,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  child: const Icon(Icons.delete_outline),
                ),
                onDismissed: (_) => store.remove(note.id),
                child: ListTile(
                  title: Text(
                    note.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    note.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    MaterialLocalizations.of(context)
                        .formatShortDate(note.createdAt),
                  ),
                  onTap: () => AddNoteScreen.open(context, store, existing: note),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
