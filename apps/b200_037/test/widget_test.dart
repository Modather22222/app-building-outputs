import 'package:bound_b200_037/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the daily checklist and toggles a habit', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('0 of 4 completed'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(4));

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('1 of 4 completed'), findsOneWidget);
    expect(find.text('3 left'), findsOneWidget);
  });
}
