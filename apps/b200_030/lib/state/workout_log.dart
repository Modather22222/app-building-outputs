import 'package:flutter/foundation.dart';

import '../models/exercise.dart';
import '../models/workout_set.dart';

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];
  int _nextId = 1;

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalExercises => _exercises.length;

  int get totalSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get completedSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.completedSets);

  int get totalReps =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.totalReps);

  double get totalVolume =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.volume);

  void addExercise({
    required String name,
    required int sets,
    required int reps,
    required double weight,
  }) {
    _exercises.add(
      Exercise(
        id: 'e${_nextId++}',
        name: name.trim(),
        sets: List<WorkoutSet>.generate(
          sets,
          (_) => WorkoutSet(reps: reps, weight: weight),
        ),
      ),
    );
    notifyListeners();
  }

  void toggleSet(String exerciseId, int setIndex) {
    for (final exercise in _exercises) {
      if (exercise.id == exerciseId &&
          setIndex >= 0 &&
          setIndex < exercise.sets.length) {
        final set = exercise.sets[setIndex];
        set.completed = !set.completed;
        notifyListeners();
        return;
      }
    }
  }

  void addSet(String exerciseId) {
    for (final exercise in _exercises) {
      if (exercise.id == exerciseId) {
        final last = exercise.sets.isEmpty ? null : exercise.sets.last;
        exercise.sets.add(
          WorkoutSet(reps: last?.reps ?? 10, weight: last?.weight ?? 0),
        );
        notifyListeners();
        return;
      }
    }
  }

  void removeExercise(String exerciseId) {
    _exercises.removeWhere((exercise) => exercise.id == exerciseId);
    notifyListeners();
  }

  void clearAll() {
    if (_exercises.isEmpty) {
      return;
    }
    _exercises.clear();
    notifyListeners();
  }
}
