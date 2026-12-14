import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutStore extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get totalReps =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.totalReps);

  double get totalVolume =>
      _exercises.fold(0.0, (sum, exercise) => sum + exercise.volume);

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _exercises.add(Exercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    if (_exercises.remove(exercise)) {
      notifyListeners();
    }
  }

  void addSet(Exercise exercise, WorkoutSet set) {
    if (!_exercises.contains(exercise)) {
      return;
    }
    exercise.sets.add(set);
    notifyListeners();
  }

  void removeSet(Exercise exercise, WorkoutSet set) {
    if (exercise.sets.remove(set)) {
      notifyListeners();
    }
  }

  void clear() {
    if (_exercises.isEmpty) {
      return;
    }
    _exercises.clear();
    notifyListeners();
  }
}
