import 'package:flutter/material.dart';

/// A single logged set: weight (optional) and reps.
class ExerciseSet {
  ExerciseSet({required this.weightKg, required this.reps, this.done = false});

  final double? weightKg;
  final int reps;
  bool done;

  ExerciseSet copyWith({double? weightKg, int? reps, bool? done}) =>
      ExerciseSet(
        weightKg: weightKg ?? this.weightKg,
        reps: reps ?? this.reps,
        done: done ?? this.done,
      );
}

/// An exercise with a name and its logged sets.
class Exercise {
  Exercise({required this.id, required this.name, required this.sets});

  final String id;
  final String name;
  final List<ExerciseSet> sets;

  int get completedSets => sets.where((s) => s.done).length;

  String get summary => '${sets.length} sets × ${sets.first.reps} reps';
}

/// In-memory store for the whole workout session.
class WorkoutStore extends ChangeNotifier {
  final List<Exercise> _exercises = [];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets =>
      _exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get completedSets =>
      _exercises.fold(0, (sum, e) => sum + e.completedSets);

  void addExercise(String name, {double? weightKg, int reps = 8}) {
    _exercises.add(Exercise(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      sets: [ExerciseSet(weightKg: weightKg, reps: reps)],
    ));
    notifyListeners();
  }

  void addSet(Exercise exercise, {double? weightKg, required int reps}) {
    exercise.sets.add(ExerciseSet(weightKg: weightKg, reps: reps));
    notifyListeners();
  }

  void toggleSet(Exercise exercise, ExerciseSet set) {
    set.done = !set.done;
    notifyListeners();
  }

  void removeSet(Exercise exercise, ExerciseSet set) {
    exercise.sets.remove(set);
    if (exercise.sets.isEmpty) {
      _exercises.remove(exercise);
    }
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    _exercises.remove(exercise);
    notifyListeners();
  }
}
