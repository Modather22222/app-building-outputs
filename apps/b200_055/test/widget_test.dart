import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_055/main.dart';

void main() {
  testWidgets('logs a workout with sets and reps', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('No workouts yet'), findsOneWidget);

    await tester.tap(find.text('Log workout'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('exercise-field')),
      'Bench Press',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('3 sets × 10 reps'), findsOneWidget);
  });
}
