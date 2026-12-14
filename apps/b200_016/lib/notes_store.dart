import 'package:flutter/widgets.dart';

class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String body;
  final DateTime createdAt;
}

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 1;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void addNote({required String title, required String body}) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      return;
    }
    _notes.insert(
      0,
      Note(
        id: _nextId++,
        title: trimmedTitle,
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void deleteNote(int id) {
    final before = _notes.length;
    _notes.removeWhere((note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }
}

class NotesScope extends InheritedNotifier<NotesStore> {
  const NotesScope({
    super.key,
    required NotesStore store,
    required super.child,
  }) : super(notifier: store);

  static NotesStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'NotesScope not found in widget tree');
    return scope!.notifier!;
  }
}
