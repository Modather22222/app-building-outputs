import 'package:flutter/foundation.dart';

import '../models/workout_entry.dart';

class WorkoutStore extends ChangeNotifier {
  WorkoutStore({List<WorkoutEntry>? entries})
    : _entries = List<WorkoutEntry>.of(entries ?? const <WorkoutEntry>[]);

  factory WorkoutStore.seeded() {
    final now = DateTime.now();
    return WorkoutStore(
      entries: <WorkoutEntry>[
        WorkoutEntry(
          id: 'seed-bench',
          exercise: 'Bench Press',
          sets: 4,
          reps: 8,
          loggedAt: now.subtract(const Duration(hours: 2)),
        ),
        WorkoutEntry(
          id: 'seed-squat',
          exercise: 'Back Squat',
          sets: 3,
          reps: 10,
          loggedAt: now.subtract(const Duration(hours: 26)),
        ),
        WorkoutEntry(
          id: 'seed-deadlift',
          exercise: 'Deadlift',
          sets: 3,
          reps: 5,
          loggedAt: now.subtract(const Duration(days: 2)),
        ),
        WorkoutEntry(
          id: 'seed-pullup',
          exercise: 'Pull-up',
          sets: 3,
          reps: 8,
          loggedAt: now.subtract(const Duration(days: 3)),
        ),
      ],
    );
  }

  final List<WorkoutEntry> _entries;

  List<WorkoutEntry> get entries => List<WorkoutEntry>.unmodifiable(_entries);

  int get totalSets => _entries.fold<int>(
    0,
    (int total, WorkoutEntry entry) => total + entry.sets,
  );

  int get totalReps => _entries.fold<int>(
    0,
    (int total, WorkoutEntry entry) => total + entry.totalReps,
  );

  void addEntry({
    required String exercise,
    required int sets,
    required int reps,
    DateTime? loggedAt,
  }) {
    final DateTime timestamp = loggedAt ?? DateTime.now();
    _entries.insert(
      0,
      WorkoutEntry(
        id: '${timestamp.microsecondsSinceEpoch}-${_entries.length}',
        exercise: exercise.trim(),
        sets: sets,
        reps: reps,
        loggedAt: timestamp,
      ),
    );
    notifyListeners();
  }

  void removeEntry(String id) {
    _entries.removeWhere((WorkoutEntry entry) => entry.id == id);
    notifyListeners();
  }

  void clear() {
    if (_entries.isEmpty) {
      return;
    }
    _entries.clear();
    notifyListeners();
  }
}
