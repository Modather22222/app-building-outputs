import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_b2load13/main.dart';

void main() {
  testWidgets('smoke test: renders list, adds and checks an item',
      (WidgetTester tester) async {
    await tester.pumpWidget(const GroceryListApp());

    expect(find.text('Grocery List'), findsOneWidget);
    expect(find.text('Your list is empty. Add an item above.'),
        findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Bananas');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('Bananas'), findsOneWidget);
    expect(find.text('1 of 1 items left'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    expect(find.text('0 of 1 items left'), findsOneWidget);
  });
}
