import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_042/main.dart';

void main() {
  testWidgets('renders the daily habit checklist', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pump();

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.byKey(const Key('habit-checklist')), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
