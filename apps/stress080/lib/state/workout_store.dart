import 'package:flutter/widgets.dart';

import '../models/workout.dart';

/// In-memory store for all workouts. Widgets listen via [StoreScope].
class WorkoutStore extends ChangeNotifier {
  final List<Workout> _workouts = [];

  List<Workout> get workouts => List.unmodifiable(_workouts);

  void addWorkout(Workout workout) {
    _workouts.insert(0, workout);
    notifyListeners();
  }

  void updateWorkout(Workout workout) {
    final index = _workouts.indexWhere((w) => w.id == workout.id);
    if (index == -1) return;
    _workouts[index] = workout;
    notifyListeners();
  }

  void removeWorkout(String id) {
    _workouts.removeWhere((w) => w.id == id);
    notifyListeners();
  }
}

/// Provides the [WorkoutStore] to the widget tree and rebuilds dependents
/// whenever the store notifies.
class StoreScope extends InheritedNotifier<WorkoutStore> {
  const StoreScope({super.key, required WorkoutStore store, required super.child})
      : super(notifier: store);

  static WorkoutStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
