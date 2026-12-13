import 'package:flutter/foundation.dart';

/// Formats a kilogram value without trailing ".0" (e.g. 77.5 -> "77.5", 80 -> "80").
String formatKg(double kg) =>
    kg == kg.roundToDouble() ? kg.toInt().toString() : kg.toStringAsFixed(1);

@immutable
class SetEntry {
  const SetEntry({required this.reps, this.weightKg = 0});

  final int reps;
  final double weightKg;

  double get volume => reps * weightKg;

  SetEntry copyWith({int? reps, double? weightKg}) => SetEntry(
        reps: reps ?? this.reps,
        weightKg: weightKg ?? this.weightKg,
      );
}

@immutable
class Workout {
  Workout({
    required this.id,
    required this.exercise,
    required this.createdAt,
    List<SetEntry>? sets,
  })  : sets = sets ?? const [];

  final String id;
  final String exercise;
  final DateTime createdAt;
  final List<SetEntry> sets;

  String get title => exercise.trim().isEmpty ? 'Untitled' : exercise.trim();
  int get totalReps => sets.fold<int>(0, (sum, s) => sum + s.reps);
  double get totalVolume => sets.fold<double>(0, (sum, s) => sum + s.volume);

  String get summary {
    final parts = <String>['${sets.length} sets', '$totalReps reps'];
    if (totalVolume > 0) parts.add('${formatKg(totalVolume)} kg');
    return parts.join(' · ');
  }

  Workout copyWith({String? exercise, List<SetEntry>? sets}) => Workout(
        id: id,
        exercise: exercise ?? this.exercise,
        createdAt: createdAt,
        sets: sets ?? this.sets,
      );
}
