import 'package:bound_b200_117/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('daily checklist renders and toggling updates progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily Checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.text('2 of 4 habits completed today'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('toggle_seed_water')));
    await tester.pumpAndSettle();

    expect(find.text('1 of 4 habits completed today'), findsOneWidget);
  });
}
