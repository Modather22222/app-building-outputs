import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress067/main.dart';

void main() {
  testWidgets('renders the daily checklist with seeded habits', (
    tester,
  ) async {
    await tester.pumpWidget(const StressStress067App());

    expect(find.text('Stress stress067'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
