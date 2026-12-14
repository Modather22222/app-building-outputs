class WorkoutEntry {
  WorkoutEntry({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.reps,
    this.weight = 0,
    DateTime? performedAt,
  }) : performedAt = performedAt ?? DateTime.now();

  final String id;
  final String exercise;
  final int sets;
  final int reps;
  final double weight;
  final DateTime performedAt;

  int get totalReps => sets * reps;

  double get volume => totalReps * weight;

  bool get isBodyweight => weight <= 0;
}
