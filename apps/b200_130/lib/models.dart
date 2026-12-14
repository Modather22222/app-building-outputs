String formatWeight(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(1);
}

class WorkoutSet {
  WorkoutSet({required this.reps, this.weight = 0, this.completed = false});

  int reps;
  double weight;
  bool completed;
}

class Exercise {
  Exercise({required this.id, required this.name, List<WorkoutSet>? sets})
      : sets = sets ?? <WorkoutSet>[];

  final String id;
  String name;
  final List<WorkoutSet> sets;

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);

  double get totalVolume =>
      sets.fold(0.0, (sum, set) => sum + set.reps * set.weight);
}

class Workout {
  Workout({
    required this.id,
    required this.name,
    DateTime? date,
    List<Exercise>? exercises,
  })  : date = date ?? DateTime.now(),
        exercises = exercises ?? <Exercise>[];

  final String id;
  String name;
  DateTime date;
  final List<Exercise> exercises;

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get totalReps => exercises.fold(0, (sum, e) => sum + e.totalReps);

  int get completedSets => exercises.fold(
        0,
        (sum, e) => sum + e.sets.where((s) => s.completed).length,
      );

  double get totalVolume =>
      exercises.fold(0.0, (sum, e) => sum + e.totalVolume);
}
