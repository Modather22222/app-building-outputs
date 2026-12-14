import 'package:bound_b200_142/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text('Bound b200_142'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsWidgets);
  });
}
