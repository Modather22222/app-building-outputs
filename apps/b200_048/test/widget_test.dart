import 'package:bound_b200_048/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the expense tracker with seeded expenses', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
    expect(find.text('Weekly groceries'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
