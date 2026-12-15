import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore({bool seed = true}) {
    if (seed) {
      _seedNotes();
    }
  }

  final List<Note> _notes = <Note>[];
  String _query = '';
  int _idCounter = 0;

  String get query => _query;
  bool get isEmpty => _notes.isEmpty;
  int get totalCount => _notes.length;
  int get pinnedCount => _notes.where((Note note) => note.pinned).length;

  List<Note> get visibleNotes {
    final String needle = _query.trim().toLowerCase();
    final Iterable<Note> source = needle.isEmpty
        ? _notes
        : _notes.where(
            (Note note) =>
                note.title.toLowerCase().contains(needle) ||
                note.body.toLowerCase().contains(needle),
          );
    final List<Note> result = source.toList()
      ..sort((Note a, Note b) {
        if (a.pinned != b.pinned) {
          return a.pinned ? -1 : 1;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });
    return result;
  }

  Note? byId(String id) {
    for (final Note note in _notes) {
      if (note.id == id) {
        return note;
      }
    }
    return null;
  }

  void setQuery(String value) {
    final String next = value.trim();
    if (next == _query) {
      return;
    }
    _query = next;
    notifyListeners();
  }

  Note addNote({required String title, required String body}) {
    final DateTime now = DateTime.now();
    final Note note = Note(
      id: 'note-${now.microsecondsSinceEpoch}-${_idCounter++}',
      title: title.trim(),
      body: body.trim(),
      createdAt: now,
      updatedAt: now,
    );
    _notes.add(note);
    notifyListeners();
    return note;
  }

  void updateNote(String id, {required String title, required String body}) {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      return;
    }
    _notes[index] = _notes[index].copyWith(
      title: title.trim(),
      body: body.trim(),
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void togglePin(String id) {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      return;
    }
    _notes[index] = _notes[index].copyWith(pinned: !_notes[index].pinned);
    notifyListeners();
  }

  void deleteNote(String id) {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      return;
    }
    _notes.removeAt(index);
    notifyListeners();
  }

  void restoreNote(Note note) {
    if (byId(note.id) != null) {
      return;
    }
    _notes.add(note);
    notifyListeners();
  }

  void _seedNotes() {
    final DateTime now = DateTime.now();
    _notes.addAll(<Note>[
      Note(
        id: 'note-seed-1',
        title: 'Morning pages',
        body: 'Three things for today:\n'
            '1. Sketch the onboarding flow\n'
            '2. Call the print studio\n'
            '3. Walk before lunch',
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        pinned: true,
      ),
      Note(
        id: 'note-seed-2',
        title: 'Grocery run',
        body: 'Oat milk\nLemons\nSourdough\nCoffee beans, light roast',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Note(
        id: 'note-seed-3',
        title: 'Reading nook idea',
        body: 'Low shelf under the window, a warm lamp, and the wicker chair '
            'from the flea market.',
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 4)),
      ),
    ]);
  }
}
