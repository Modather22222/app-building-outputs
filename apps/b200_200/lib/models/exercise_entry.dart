class ExerciseEntry {
  ExerciseEntry({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.weight,
  });

  final String id;
  final String name;
  final int sets;
  final int reps;
  final double? weight;
  final Set<int> completedSets = <int>{};

  int get completedCount => completedSets.length;

  int get plannedReps => sets * reps;

  int get completedReps => completedCount * reps;

  double get volume => weight == null ? 0 : weight! * completedReps;

  double get plannedVolume => weight == null ? 0 : weight! * plannedReps;

  void toggleSet(int index) {
    if (!completedSets.add(index)) {
      completedSets.remove(index);
    }
  }
}

class ExerciseDraft {
  const ExerciseDraft({
    required this.name,
    required this.sets,
    required this.reps,
    this.weight,
  });

  final String name;
  final int sets;
  final int reps;
  final double? weight;
}
