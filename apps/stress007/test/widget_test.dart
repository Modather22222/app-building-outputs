import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress007/main.dart';

void main() {
  testWidgets('renders the daily checklist for today', (tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Stress stress007'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
