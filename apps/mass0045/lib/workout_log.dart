import 'package:flutter/foundation.dart';

/// A single logged set: reps plus optional weight in kg.
class WorkoutSet {
  WorkoutSet({required this.reps, this.weight = 0, this.done = false});

  final int reps;
  final double weight;
  bool done;
}

/// An exercise with a name and its logged sets.
class Exercise {
  Exercise({required this.id, required this.name, List<WorkoutSet>? sets})
      : sets = sets ?? [];

  final String id;
  final String name;
  final List<WorkoutSet> sets;

  int get completedSets => sets.where((s) => s.done).length;

  int get totalReps =>
      sets.where((s) => s.done).fold(0, (sum, s) => sum + s.reps);
}

/// In-memory store for the whole session.
class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = [];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets => _exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get completedSets =>
      _exercises.fold(0, (sum, e) => sum + e.completedSets);

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
    ));
    notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void addSet(String exerciseId, {required int reps, double weight = 0}) {
    final exercise = _find(exerciseId);
    if (exercise == null || reps <= 0) return;
    exercise.sets.add(WorkoutSet(reps: reps, weight: weight));
    notifyListeners();
  }

  void toggleSet(String exerciseId, int index) {
    final exercise = _find(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    exercise.sets[index].done = !exercise.sets[index].done;
    notifyListeners();
  }

  void removeSet(String exerciseId, int index) {
    final exercise = _find(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    exercise.sets.removeAt(index);
    notifyListeners();
  }

  Exercise? _find(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }
}
