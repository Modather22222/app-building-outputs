class WorkoutEntry {
  WorkoutEntry({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.reps,
    this.weight,
  });

  final String id;
  final String exercise;
  final int sets;
  final int reps;
  final double? weight;

  int get totalReps => sets * reps;

  double get volume => (weight ?? 0) * totalReps;
}
