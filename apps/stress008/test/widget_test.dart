import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress008/main.dart';

void main() {
  testWidgets('renders the expense list with totals and entries',
      (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('\$91.20'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
