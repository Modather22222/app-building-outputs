import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_077/main.dart';

void main() {
  testWidgets('renders the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());

    expect(find.text('Daily Habits'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
