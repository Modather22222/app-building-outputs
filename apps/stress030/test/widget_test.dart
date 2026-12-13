import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress030/main.dart';

void main() {
  testWidgets('renders the workout log home screen', (tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Stress stress030'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
    expect(find.byKey(const ValueKey('add-exercise-fab')), findsOneWidget);
  });
}
