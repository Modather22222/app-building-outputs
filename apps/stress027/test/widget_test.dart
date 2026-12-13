import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress027/main.dart';
import 'package:stress_stress027/state/habit_store.dart';

void main() {
  testWidgets('daily checklist renders seeded habits', (tester) async {
    await tester.pumpWidget(StressApp(store: HabitStore()));

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning stretch'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('tapping a habit checks it off for today', (tester) async {
    final store = HabitStore();
    await tester.pumpWidget(StressApp(store: store));

    expect(store.doneToday, 0);
    await tester.tap(find.text('Morning stretch'));
    await tester.pump();

    expect(store.doneToday, 1);
    expect(store.habits.firstWhere((h) => h.name == 'Morning stretch').isDoneOn(DateTime.now()), isTrue);
  });
}
