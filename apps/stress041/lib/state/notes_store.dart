import 'package:flutter/foundation.dart';

import '../models/note.dart';

/// In-memory store of notes; notifyListeners drives list updates.
class NotesStore extends ChangeNotifier {
  NotesStore() {
    _notes.add(
      Note(
        id: 'seed-1',
        title: 'Welcome to Stress stress041',
        body:
            'Tap "Add note" to capture a thought. Use the trash icon on a '
            'note to delete it. Notes live in memory for this session.',
        createdAt: DateTime(2026, 12, 13),
      ),
    );
  }

  final List<Note> _notes = <Note>[];
  int _nextId = 1;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  void addNote({required String title, required String body}) {
    _notes.insert(
      0,
      Note(
        id: 'note-$_nextId',
        title: title.trim(),
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    _nextId += 1;
    notifyListeners();
  }

  void removeNote(String id) {
    _notes.removeWhere((Note note) => note.id == id);
    notifyListeners();
  }
}
