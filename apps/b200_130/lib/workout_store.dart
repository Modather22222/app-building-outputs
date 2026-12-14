import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutStore extends ChangeNotifier {
  WorkoutStore();

  WorkoutStore.seeded() {
    final workout = Workout(id: _id(), name: 'Push Day');
    workout.exercises.add(
      Exercise(
        id: _id(),
        name: 'Bench Press',
        sets: [
          WorkoutSet(reps: 10, weight: 60),
          WorkoutSet(reps: 8, weight: 70),
          WorkoutSet(reps: 6, weight: 75),
        ],
      ),
    );
    workout.exercises.add(
      Exercise(
        id: _id(),
        name: 'Overhead Press',
        sets: [
          WorkoutSet(reps: 12, weight: 30),
          WorkoutSet(reps: 10, weight: 35, completed: true),
        ],
      ),
    );
    _workouts.add(workout);
  }

  final List<Workout> _workouts = <Workout>[];
  int _seq = 0;

  List<Workout> get workouts => List.unmodifiable(_workouts);

  String _id() => '${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  Workout? workoutById(String id) => _workout(id);

  Workout? _workout(String id) {
    for (final workout in _workouts) {
      if (workout.id == id) {
        return workout;
      }
    }
    return null;
  }

  void addWorkout(String name) {
    _workouts.insert(0, Workout(id: _id(), name: name.trim()));
    notifyListeners();
  }

  void deleteWorkout(String workoutId) {
    _workouts.removeWhere((w) => w.id == workoutId);
    notifyListeners();
  }

  void addExercise(String workoutId, String name) {
    _workout(workoutId)?.exercises.add(
      Exercise(id: _id(), name: name.trim()),
    );
    notifyListeners();
  }

  void deleteExercise(String workoutId, String exerciseId) {
    _workout(workoutId)
        ?.exercises
        .removeWhere((e) => e.id == exerciseId);
    notifyListeners();
  }

  void addSet(
    String workoutId,
    String exerciseId, {
    required int reps,
    double weight = 0,
  }) {
    final workout = _workout(workoutId);
    if (workout == null) {
      return;
    }
    for (final exercise in workout.exercises) {
      if (exercise.id == exerciseId) {
        exercise.sets.add(WorkoutSet(reps: reps, weight: weight));
      }
    }
    notifyListeners();
  }

  void toggleSet(String workoutId, String exerciseId, int index) {
    final workout = _workout(workoutId);
    if (workout == null) {
      return;
    }
    for (final exercise in workout.exercises) {
      if (exercise.id == exerciseId &&
          index >= 0 &&
          index < exercise.sets.length) {
        exercise.sets[index].completed = !exercise.sets[index].completed;
      }
    }
    notifyListeners();
  }

  void deleteSet(String workoutId, String exerciseId, int index) {
    final workout = _workout(workoutId);
    if (workout == null) {
      return;
    }
    for (final exercise in workout.exercises) {
      if (exercise.id == exerciseId &&
          index >= 0 &&
          index < exercise.sets.length) {
        exercise.sets.removeAt(index);
      }
    }
    notifyListeners();
  }
}
