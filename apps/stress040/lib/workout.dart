import 'package:flutter/foundation.dart';

/// A single exercise tracked in the workout log.
class WorkoutEntry {
  WorkoutEntry({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.completedSets = 0,
  });

  final String id;
  final String name;
  final int sets;
  final int reps;
  int completedSets;

  bool get isComplete => completedSets >= sets;
}

/// In-memory workout log: exercises with set/rep targets and progress.
class WorkoutLog extends ChangeNotifier {
  WorkoutLog() : _entries = _defaultEntries();

  final List<WorkoutEntry> _entries;

  static List<WorkoutEntry> _defaultEntries() => [
    WorkoutEntry(id: 'seed-bench', name: 'Bench Press', sets: 3, reps: 8),
    WorkoutEntry(id: 'seed-squat', name: 'Squat', sets: 4, reps: 6),
    WorkoutEntry(id: 'seed-pullup', name: 'Pull-up', sets: 3, reps: 10),
  ];

  List<WorkoutEntry> get entries => List.unmodifiable(_entries);

  int get totalSets => _entries.fold(0, (total, entry) => total + entry.sets);

  int get completedSets =>
      _entries.fold(0, (total, entry) => total + entry.completedSets);

  void add({required String name, required int sets, required int reps}) {
    _entries.add(
      WorkoutEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        sets: sets,
        reps: reps,
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    _entries.removeWhere((entry) => entry.id == id);
    notifyListeners();
  }

  /// Logs one more completed set, up to the target.
  void completeSet(String id) {
    for (final entry in _entries) {
      if (entry.id == id && !entry.isComplete) {
        entry.completedSets++;
        notifyListeners();
        return;
      }
    }
  }

  /// Clears progress back to zero sets.
  void reset(String id) {
    for (final entry in _entries) {
      if (entry.id == id && entry.completedSets != 0) {
        entry.completedSets = 0;
        notifyListeners();
        return;
      }
    }
  }
}
