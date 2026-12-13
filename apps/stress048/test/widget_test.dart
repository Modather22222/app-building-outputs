import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress048/main.dart';

void main() {
  testWidgets('expense tracker renders the home screen', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Stress stress048'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
