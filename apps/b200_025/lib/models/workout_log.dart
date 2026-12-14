import 'package:flutter/foundation.dart';

import 'workout_entry.dart';

class WorkoutLog extends ChangeNotifier {
  WorkoutLog({List<WorkoutEntry>? seed}) : _entries = [...?seed];

  final List<WorkoutEntry> _entries;

  List<WorkoutEntry> get entries => List.unmodifiable(_entries);

  bool get isEmpty => _entries.isEmpty;

  int get exerciseCount => _entries.length;

  int get totalSets => _entries.fold(0, (sum, entry) => sum + entry.sets);

  int get totalReps => _entries.fold(0, (sum, entry) => sum + entry.totalReps);

  double get totalVolumeKg =>
      _entries.fold(0.0, (sum, entry) => sum + entry.volumeKg);

  void add(WorkoutEntry entry) {
    _entries.insert(0, entry);
    notifyListeners();
  }

  void update(WorkoutEntry entry) {
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      return;
    }
    _entries[index] = entry;
    notifyListeners();
  }

  void remove(String id) {
    _entries.removeWhere((entry) => entry.id == id);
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
