import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress017/main.dart';

void main() {
  testWidgets('renders today’s checklist with seeded habits', (
    tester,
  ) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Stress stress017'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
