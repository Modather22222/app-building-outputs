import 'package:flutter/foundation.dart';

@immutable
class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
}

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List.unmodifiable(_notes);

  void add(String title, String body) {
    _notes.add(
      Note(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim().isEmpty ? 'Untitled' : title.trim(),
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }
}
