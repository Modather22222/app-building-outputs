import 'package:flutter/foundation.dart';

import '../models/exercise_entry.dart';

class WorkoutLog extends ChangeNotifier {
  final List<ExerciseEntry> _entries = <ExerciseEntry>[];

  List<ExerciseEntry> get entries => List<ExerciseEntry>.unmodifiable(_entries);

  bool get isEmpty => _entries.isEmpty;

  int get exerciseCount => _entries.length;

  int get totalSets => _entries.fold(0, (sum, entry) => sum + entry.sets);

  int get completedSets =>
      _entries.fold(0, (sum, entry) => sum + entry.completedCount);

  int get totalReps => _entries.fold(0, (sum, entry) => sum + entry.plannedReps);

  int get completedReps =>
      _entries.fold(0, (sum, entry) => sum + entry.completedReps);

  double get volume =>
      _entries.fold(0.0, (sum, entry) => sum + entry.volume);

  double get plannedVolume =>
      _entries.fold(0.0, (sum, entry) => sum + entry.plannedVolume);

  void add(ExerciseDraft draft) {
    _entries.add(
      ExerciseEntry(
        id: '${DateTime.now().microsecondsSinceEpoch}-${_entries.length}',
        name: draft.name,
        sets: draft.sets,
        reps: draft.reps,
        weight: draft.weight,
      ),
    );
    notifyListeners();
  }

  void remove(ExerciseEntry entry) {
    _entries.removeWhere((item) => item.id == entry.id);
    notifyListeners();
  }

  void toggleSet(ExerciseEntry entry, int index) {
    entry.toggleSet(index);
    notifyListeners();
  }

  void clear() {
    _entries.clear();
    notifyListeners();
  }
}
