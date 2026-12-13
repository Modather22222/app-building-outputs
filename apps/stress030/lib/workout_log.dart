import 'package:flutter/foundation.dart';

class ExerciseSet {
  ExerciseSet({required this.reps, this.weightKg});

  final int reps;
  final double? weightKg;
  bool done = false;
}

class Exercise {
  Exercise({required this.name});

  final String name;
  final List<ExerciseSet> sets = [];
}

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = [];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get totalSets =>
      _exercises.fold(0, (count, exercise) => count + exercise.sets.length);

  int get doneSets => _exercises.fold(
      0,
      (count, exercise) =>
          count + exercise.sets.where((set) => set.done).length);

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    _exercises.remove(exercise);
    notifyListeners();
  }

  void addSet(Exercise exercise, int reps, double? weightKg) {
    exercise.sets.add(ExerciseSet(reps: reps, weightKg: weightKg));
    notifyListeners();
  }

  void removeSet(Exercise exercise, ExerciseSet set) {
    exercise.sets.remove(set);
    notifyListeners();
  }

  void toggleSet(Exercise exercise, ExerciseSet set) {
    set.done = !set.done;
    notifyListeners();
  }
}
