import 'package:flutter/foundation.dart';

import '../models/note.dart';

/// In-memory store of notes. Notifies listeners on every change.
class NotesStore extends ChangeNotifier {
  NotesStore() {
    _notes.addAll([
      Note(
        id: 'seed-welcome',
        title: 'Welcome',
        body: 'Tap the + button to add a note. Swipe a note left to delete it.',
        createdAt: DateTime(2026, 12, 13, 9),
      ),
      Note(
        id: 'seed-ideas',
        title: 'Ideas',
        body: 'Everything you write here lives in memory for this session.',
        createdAt: DateTime(2026, 12, 13, 10),
      ),
    ]);
  }

  final List<Note> _notes = [];

  List<Note> get notes => List.unmodifiable(_notes);

  void addNote({required String title, required String body}) {
    _notes.insert(
      0,
      Note(
        id: 'note-${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void deleteNote(String id) {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }
}
