import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress003/main.dart';

void main() {
  testWidgets('renders the expense tracker with seeded data', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pump();

    expect(find.widgetWithText(AppBar, appTitle), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byType(ListTile), findsAtLeastNWidgets(3));
  });
}
