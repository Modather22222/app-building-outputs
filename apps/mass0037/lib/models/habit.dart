import 'package:flutter/foundation.dart';

/// A single habit tracked by the app.
///
/// Completions are stored as a set of `yyyy-MM-dd` date keys, so history and
/// streaks can be computed without any persistence layer.
@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completions,
  }) : completions = Set<String>.unmodifiable(completions ?? const <String>{});

  final String id;
  final String name;
  final String emoji;
  final Set<String> completions;

  /// Normalized date key for a [day], e.g. `2026-12-13`.
  static String keyFor(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  bool isDoneOn(DateTime day) => completions.contains(keyFor(day));

  Habit withCompletions(Set<String> newCompletions) => Habit(
        id: id,
        name: name,
        emoji: emoji,
        completions: newCompletions,
      );
}
