class WorkoutEntry {
  const WorkoutEntry({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.loggedAt,
  });

  final String id;
  final String exercise;
  final int sets;
  final int reps;
  final DateTime loggedAt;

  int get totalReps => sets * reps;
}
