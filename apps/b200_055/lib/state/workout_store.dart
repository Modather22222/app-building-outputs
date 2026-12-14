import 'package:flutter/foundation.dart';

import '../models/workout_entry.dart';

class WorkoutStore extends ChangeNotifier {
  final List<WorkoutEntry> _entries = <WorkoutEntry>[];
  int _nextId = 1;

  List<WorkoutEntry> get entries => List<WorkoutEntry>.unmodifiable(_entries);

  bool get isEmpty => _entries.isEmpty;

  int get totalSets => _entries.fold(0, (sum, entry) => sum + entry.sets);

  int get totalReps => _entries.fold(0, (sum, entry) => sum + entry.totalReps);

  double get totalVolume => _entries.fold(0.0, (sum, entry) => sum + entry.volume);

  void add({
    required String exercise,
    required int sets,
    required int reps,
    double? weight,
  }) {
    _entries.insert(
      0,
      WorkoutEntry(
        id: '${_nextId++}',
        exercise: exercise,
        sets: sets,
        reps: reps,
        weight: weight,
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    _entries.removeWhere((entry) => entry.id == id);
    notifyListeners();
  }
}
