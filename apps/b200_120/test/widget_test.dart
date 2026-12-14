import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_120/main.dart';

void main() {
  testWidgets('renders the workout log with seeded exercises', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Squats'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('marks a set complete and updates progress', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('0 of 8 sets complete  •  0 reps logged'), findsOneWidget);

    await tester.tap(find.text('Set 1 · 10 reps').first);
    await tester.pumpAndSettle();

    expect(find.text('1 of 8 sets complete  •  10 reps logged'), findsOneWidget);
  });
}
