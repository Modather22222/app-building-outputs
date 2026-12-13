import 'package:flutter/foundation.dart';

import '../models/note.dart';

/// In-memory store of notes. Listeners are notified on every mutation.
class NotesStore extends ChangeNotifier {
  NotesStore({List<Note> seed = const []}) : _notes = List.of(seed);

  final List<Note> _notes;

  List<Note> get notes => List.unmodifiable(_notes);

  void addNote({required String title, required String body}) {
    _notes.add(Note(
      id: 'note-${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      body: body.trim(),
      createdAt: DateTime.now(),
    ));
    notifyListeners();
  }

  void removeNote(String id) {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }
}
