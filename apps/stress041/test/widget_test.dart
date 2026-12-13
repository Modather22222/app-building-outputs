import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress041/main.dart';

void main() {
  testWidgets('notes list renders seeded note and add button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StressStress041App());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Welcome to Stress stress041'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
