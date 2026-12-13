import 'package:flutter/foundation.dart';

/// A single trackable habit and the set of days it was completed.
@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.completedDays,
  });

  final String id;
  final String name;
  final String emoji;

  /// Keys of completed days in `yyyy-MM-dd` local-date format.
  final Set<String> completedDays;

  static String keyFor(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  bool isDoneOn(DateTime day) => completedDays.contains(keyFor(day));

  /// Returns a copy of this habit with [day] toggled on/off.
  Habit toggleDay(DateTime day) {
    final key = keyFor(day);
    final next = Set<String>.from(completedDays);
    if (!next.remove(key)) next.add(key);
    return Habit(id: id, name: name, emoji: emoji, completedDays: next);
  }

  /// Number of consecutive completed days ending today (or, when today is not
  /// checked off yet, ending yesterday).
  int currentStreak({DateTime? now}) {
    var day = now ?? DateTime.now();
    if (!isDoneOn(day)) day = day.subtract(const Duration(days: 1));
    var streak = 0;
    while (isDoneOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Habit copyWith({String? name, String? emoji, Set<String>? completedDays}) =>
      Habit(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        completedDays: completedDays ?? this.completedDays,
      );
}
