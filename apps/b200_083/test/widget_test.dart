import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_083/main.dart';

void main() {
  testWidgets('renders the expense tracker with its core widgets', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseApp());

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.byKey(const Key('add-expense-button')), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
  });
}
