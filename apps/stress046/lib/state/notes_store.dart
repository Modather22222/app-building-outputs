import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List.unmodifiable(_notes);

  void addNote({required String title, required String body}) {
    _notes.add(
      Note(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeNote(String id) {
    _notes.removeWhere((Note note) => note.id == id);
    notifyListeners();
  }
}
