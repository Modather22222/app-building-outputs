import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress055/main.dart';

void main() {
  testWidgets('renders the workout log with seeded exercises', (tester) async {
    await tester.pumpWidget(const StressStress055App());

    expect(find.text('Stress stress055'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('10 reps × 60 kg'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
