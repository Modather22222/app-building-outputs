import 'package:flutter/widgets.dart';

import '../models/password_note.dart';

/// In-memory store of password notes.
class Vault extends ChangeNotifier {
  Vault({List<PasswordNote>? initialNotes})
      : _notes = List.of(initialNotes ?? _defaultNotes);

  static const List<PasswordNote> _defaultNotes = [
    PasswordNote(
      id: 'seed-1',
      title: 'Email — personal',
      username: 'me@example.com',
      password: 'correct-horse-42',
      note: 'Primary mailbox. Recovery: backup@example.com',
    ),
    PasswordNote(
      id: 'seed-2',
      title: 'GitHub',
      username: 'b2load17',
      password: 'battery-staple-9!',
      note: 'Work and open source.',
    ),
    PasswordNote(
      id: 'seed-3',
      title: 'Wi-Fi (home)',
      username: 'TP-Link Archer',
      password: 'Fiber!2024#home',
      note: 'Guest network: welcome-please',
    ),
  ];

  final List<PasswordNote> _notes;

  List<PasswordNote> get notes => List.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void add(PasswordNote note) {
    _notes.insert(0, note);
    notifyListeners();
  }

  void update(PasswordNote note) {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = note;
      notifyListeners();
    }
  }

  /// Removes the note with [id], returning it (for undo) or null if missing.
  PasswordNote? remove(String id) {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return null;
    final removed = _notes.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restore(PasswordNote note, int index) {
    final at = index.clamp(0, _notes.length).toInt();
    _notes.insert(at, note);
    notifyListeners();
  }
}

/// Provides the [Vault] to the tree and rebuilds dependents on changes.
class VaultScope extends InheritedNotifier<Vault> {
  const VaultScope({super.key, required Vault vault, required super.child})
      : super(notifier: vault);

  static Vault of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<VaultScope>()!.notifier!;
}
