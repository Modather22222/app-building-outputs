import 'package:flutter/foundation.dart';

/// A single set within an exercise.
class ExerciseSet {
  ExerciseSet({required this.reps, this.completed = false});

  final int reps;
  bool completed;
}

/// An exercise made up of one or more sets.
class Exercise {
  Exercise({required this.id, required this.name, required this.sets});

  final String id;
  final String name;
  final List<ExerciseSet> sets;

  int get completedSets => sets.where((s) => s.completed).length;
  int get completedReps =>
      sets.fold(0, (sum, s) => sum + (s.completed ? s.reps : 0));
}

/// In-memory workout state shared with the widget tree.
class WorkoutStore extends ChangeNotifier {
  WorkoutStore() {
    _seed();
  }

  final List<Exercise> _exercises = [];
  int _nextId = 1;

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get completedSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.completedSets);

  int get completedReps =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.completedReps);

  double get progress => totalSets == 0 ? 0 : completedSets / totalSets;

  void _seed() {
    addExercise(name: 'Bench Press', setCount: 3, reps: 10, notify: false);
    addExercise(name: 'Squats', setCount: 3, reps: 12, notify: false);
    addExercise(name: 'Push-ups', setCount: 2, reps: 15, notify: false);
  }

  void addExercise({
    required String name,
    required int setCount,
    required int reps,
    bool notify = true,
  }) {
    _exercises.add(
      Exercise(
        id: 'e${_nextId++}',
        name: name,
        sets: List.generate(setCount, (_) => ExerciseSet(reps: reps)),
      ),
    );
    if (notify) notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((exercise) => exercise.id == id);
    notifyListeners();
  }

  void toggleSet(String exerciseId, int setIndex) {
    final exercise = _exercises.firstWhere((item) => item.id == exerciseId);
    final set = exercise.sets[setIndex];
    set.completed = !set.completed;
    notifyListeners();
  }

  void resetProgress() {
    for (final exercise in _exercises) {
      for (final set in exercise.sets) {
        set.completed = false;
      }
    }
    notifyListeners();
  }
}
