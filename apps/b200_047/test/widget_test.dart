import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_047/main.dart';

void main() {
  testWidgets('shows the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text("Today's Habits"), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('New habit'), findsOneWidget);
  });
}
