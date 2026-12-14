import 'package:bound_b200_025/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the workout summary and logs a new exercise', (
    tester,
  ) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Session summary'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Deadlift');
    await tester.ensureVisible(find.text('Add to log'));
    await tester.tap(find.text('Add to log'));
    await tester.pumpAndSettle();

    expect(find.text('Deadlift'), findsOneWidget);
  });
}
