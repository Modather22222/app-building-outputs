import 'workout_set.dart';

class Exercise {
  Exercise({required this.id, required this.name, required this.sets});

  final String id;
  final String name;
  final List<WorkoutSet> sets;

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);

  int get completedSets => sets.where((set) => set.completed).length;

  double get volume => sets.fold(
        0,
        (sum, set) =>
            sum + (set.completed ? set.reps * set.weight : 0),
      );
}
