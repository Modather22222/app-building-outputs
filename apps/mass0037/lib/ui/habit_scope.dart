import 'package:flutter/material.dart';

import '../state/habit_store.dart';

/// Exposes the [HabitStore] to the widget tree and rebuilds dependents
/// whenever the store notifies.
class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({super.key, required HabitStore store, required super.child})
      : super(notifier: store);

  static HabitStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HabitScope>()!.notifier!;
}
