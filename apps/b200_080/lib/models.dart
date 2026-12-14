class WorkoutSet {
  WorkoutSet({required this.weight, required this.reps});

  final double weight;
  final int reps;

  double get volume => weight * reps;
}

class Exercise {
  Exercise({required this.name});

  final String name;
  final List<WorkoutSet> sets = <WorkoutSet>[];

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);

  double get volume => sets.fold(0.0, (sum, set) => sum + set.volume);
}
