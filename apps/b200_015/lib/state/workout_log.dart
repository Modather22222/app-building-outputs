import 'package:flutter/foundation.dart';

import '../models/workout_entry.dart';

class WorkoutLog extends ChangeNotifier {
  WorkoutLog({bool withSampleData = false}) {
    if (withSampleData) {
      _entries.addAll([
        WorkoutEntry(
          id: 'sample-1',
          exercise: 'Bench Press',
          sets: 4,
          reps: 8,
          weight: 60,
        ),
        WorkoutEntry(
          id: 'sample-2',
          exercise: 'Back Squat',
          sets: 3,
          reps: 10,
          weight: 80,
        ),
      ]);
    }
  }

  final List<WorkoutEntry> _entries = [];
  int _nextId = 0;

  List<WorkoutEntry> get entries => List.unmodifiable(_entries);

  bool get isEmpty => _entries.isEmpty;

  int get totalSets => _entries.fold(0, (sum, entry) => sum + entry.sets);

  int get totalReps => _entries.fold(0, (sum, entry) => sum + entry.totalReps);

  double get totalVolume => _entries.fold(0, (sum, entry) => sum + entry.volume);

  void addEntry({
    required String exercise,
    required int sets,
    required int reps,
    double weight = 0,
  }) {
    _entries.insert(
      0,
      WorkoutEntry(
        id: 'entry-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        exercise: exercise,
        sets: sets,
        reps: reps,
        weight: weight,
      ),
    );
    notifyListeners();
  }

  void removeEntry(String id) {
    _entries.removeWhere((entry) => entry.id == id);
    notifyListeners();
  }

  void clear() {
    if (_entries.isEmpty) return;
    _entries.clear();
    notifyListeners();
  }
}
