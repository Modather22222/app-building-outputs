import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress072/main.dart';

void main() {
  testWidgets('renders seeded habits and progress header', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text('Stress stress072'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('Move for 30 minutes'), findsOneWidget);
    expect(find.text('Read 10 pages'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(3));
  });
}
