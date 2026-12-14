import 'package:flutter/foundation.dart';

class WorkoutSet {
  WorkoutSet({required this.reps, required this.weight, this.completed = false});

  int reps;
  double weight;
  bool completed;

  double get volume => completed ? reps * weight : 0;
}

class Exercise {
  Exercise({required this.id, required this.name, required this.sets});

  final String id;
  final String name;
  final List<WorkoutSet> sets;

  int get completedSets => sets.where((set) => set.completed).length;

  double get volume =>
      sets.fold(0, (total, set) => total + set.volume);
}

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];
  int _nextId = 1;

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets =>
      _exercises.fold(0, (total, exercise) => total + exercise.sets.length);

  int get completedSets =>
      _exercises.fold(0, (total, exercise) => total + exercise.completedSets);

  double get totalVolume =>
      _exercises.fold(0.0, (total, exercise) => total + exercise.volume);

  void addExercise({
    required String name,
    required int setCount,
    required int reps,
    required double weight,
  }) {
    final sets = List<WorkoutSet>.generate(
      setCount,
      (_) => WorkoutSet(reps: reps, weight: weight),
    );
    _exercises.add(
      Exercise(id: 'exercise-${_nextId++}', name: name, sets: sets),
    );
    notifyListeners();
  }

  void toggleSet(Exercise exercise, int index) {
    if (index < 0 || index >= exercise.sets.length) return;
    exercise.sets[index].completed = !exercise.sets[index].completed;
    notifyListeners();
  }

  void addSet(Exercise exercise) {
    final last = exercise.sets.isEmpty ? null : exercise.sets.last;
    exercise.sets.add(
      WorkoutSet(reps: last?.reps ?? 10, weight: last?.weight ?? 20),
    );
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    _exercises.removeWhere((item) => item.id == exercise.id);
    notifyListeners();
  }

  void clearAll() {
    if (_exercises.isEmpty) return;
    _exercises.clear();
    notifyListeners();
  }
}
