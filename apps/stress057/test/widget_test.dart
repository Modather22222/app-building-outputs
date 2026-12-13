import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress057/main.dart';

void main() {
  testWidgets('renders the daily checklist and toggles a habit',
      (tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Daily Habits'), findsOneWidget);
    expect(find.text('Morning stretch'), findsOneWidget);
    expect(find.text('0 of 3 habits completed'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();

    expect(find.text('1 of 3 habits completed'), findsOneWidget);
  });
}
