class WorkoutEntry {
  const WorkoutEntry({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.weightKg,
    required this.loggedAt,
  });

  final String id;
  final String exercise;
  final int sets;
  final int reps;
  final double weightKg;
  final DateTime loggedAt;

  int get totalReps => sets * reps;

  double get volumeKg => totalReps * weightKg;

  bool get hasWeight => weightKg > 0;
}
