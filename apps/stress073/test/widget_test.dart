import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress073/main.dart';

void main() {
  testWidgets('renders the expense list with the running total',
      (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
  });
}
