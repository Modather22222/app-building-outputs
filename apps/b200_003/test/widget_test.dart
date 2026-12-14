import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_003/main.dart';
import 'package:bound_b200_003/screens/expense_list_screen.dart';

void main() {
  testWidgets('expense tracker renders the summary and add button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(ExpenseListScreen), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
  });
}
