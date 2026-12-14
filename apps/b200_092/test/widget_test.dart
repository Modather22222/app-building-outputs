import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_092/main.dart';

void main() {
  testWidgets('renders the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pump();

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);
  });
}
