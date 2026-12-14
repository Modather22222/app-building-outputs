import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_157/main.dart';

void main() {
  testWidgets('shows the habit tracker checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const BoundApp());
    await tester.pumpAndSettle();

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();
  });
}
