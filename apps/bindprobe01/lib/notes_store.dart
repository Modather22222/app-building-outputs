import 'package:flutter/foundation.dart';

class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  String title;
  String body;
  final DateTime createdAt;
}

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 1;

  List<Note> get notes => List<Note>.unmodifiable(_notes);
  bool get isEmpty => _notes.isEmpty;

  Note addNote({required String title, required String body}) {
    final note = Note(
      id: 'note-${_nextId++}',
      title: title.trim().isEmpty ? 'Untitled note' : title.trim(),
      body: body.trim(),
      createdAt: DateTime.now(),
    );
    _notes.insert(0, note);
    notifyListeners();
    return note;
  }

  void updateNote(String id, {required String title, required String body}) {
    final index = _notes.indexWhere((Note n) => n.id == id);
    if (index == -1) return;
    _notes[index]
      ..title = title.trim().isEmpty ? 'Untitled note' : title.trim()
      ..body = body.trim();
    final updated = _notes.removeAt(index);
    _notes.insert(0, updated);
    notifyListeners();
  }

  void deleteNote(String id) {
    _notes.removeWhere((Note n) => n.id == id);
    notifyListeners();
  }
}
