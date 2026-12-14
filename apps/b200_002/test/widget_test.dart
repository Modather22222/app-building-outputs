import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_002/main.dart';

void main() {
  testWidgets('renders the daily habit checklist', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
