import 'package:bound_b200_068/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the expense tracker home screen', (tester) async {
    await tester.pumpWidget(const ExpenseApp());
    await tester.pumpAndSettle();

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Spent this month'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
