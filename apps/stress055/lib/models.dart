import 'package:flutter/foundation.dart';

/// A single logged set: how many reps at what weight.
class ExerciseSet {
  ExerciseSet({
    required this.id,
    required this.reps,
    required this.weightKg,
  });

  final String id;
  final int reps;
  final double weightKg;
}

/// An exercise that groups performed sets.
class Exercise {
  Exercise({
    required this.id,
    required this.name,
    List<ExerciseSet>? sets,
  }) : sets = sets ?? [];

  final String id;
  final String name;
  final List<ExerciseSet> sets;
}

/// In-memory state for the whole workout log.
class WorkoutLog extends ChangeNotifier {
  WorkoutLog() {
    _exercises.addAll([
      Exercise(
        id: 'seed-bench',
        name: 'Bench Press',
        sets: [
          ExerciseSet(id: 'seed-bench-1', reps: 10, weightKg: 60),
          ExerciseSet(id: 'seed-bench-2', reps: 8, weightKg: 70),
        ],
      ),
      Exercise(
        id: 'seed-squat',
        name: 'Squat',
        sets: [
          ExerciseSet(id: 'seed-squat-1', reps: 5, weightKg: 100),
        ],
      ),
    ]);
  }

  final List<Exercise> _exercises = [];
  int _idCounter = 0;

  String _nextId() => 'id-${_idCounter++}';

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get totalSets => _exercises.fold(0, (n, e) => n + e.sets.length);

  Exercise? _findById(String id) {
    for (final Exercise e in _exercises) {
      if (e.id == id) return e;
    }
    return null;
  }

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(id: _nextId(), name: trimmed));
    notifyListeners();
  }

  void removeExercise(String exerciseId) {
    _exercises.removeWhere((e) => e.id == exerciseId);
    notifyListeners();
  }

  void addSet(String exerciseId, int reps, double weightKg) {
    final Exercise? exercise = _findById(exerciseId);
    if (exercise == null || reps <= 0 || weightKg <= 0) return;
    exercise.sets.add(ExerciseSet(id: _nextId(), reps: reps, weightKg: weightKg));
    notifyListeners();
  }

  void removeSet(String exerciseId, String setId) {
    final Exercise? exercise = _findById(exerciseId);
    if (exercise == null) return;
    exercise.sets.removeWhere((s) => s.id == setId);
    notifyListeners();
  }
}
