import 'package:flutter/foundation.dart';

import 'note.dart';

/// In-memory store of notes, newest first.
class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  void add({required String title, required String body}) {
    final Note note = Note(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      body: body.trim(),
      createdAt: DateTime.now(),
    );
    _notes.insert(0, note);
    notifyListeners();
  }

  void remove(String id) {
    _notes.removeWhere((Note note) => note.id == id);
    notifyListeners();
  }
}
