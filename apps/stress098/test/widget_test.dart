import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress098/main.dart';

void main() {
  testWidgets('app builds and shows the expense list', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('\$4.50'), findsOneWidget);
  });
}
