import 'package:flutter/widgets.dart';

class Note {
  Note({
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

class NotesState extends ChangeNotifier {
  final List<Note> _notes = [];

  List<Note> get notes => List.unmodifiable(_notes);

  void addNote(String title, String body) {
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
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }
}

class NotesScope extends InheritedNotifier<NotesState> {
  const NotesScope({super.key, required NotesState state, required super.child})
    : super(notifier: state);

  static NotesState of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<NotesScope>()
          ?.notifier ??
      (throw FlutterError('No NotesScope found in context'));
}
