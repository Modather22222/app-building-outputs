import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_151/main.dart';

void main() {
  testWidgets('shows notes empty state and can add a note', (tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.text('Add note'));
    await tester.pumpAndSettle();

    expect(find.text('Add note'), findsWidgets);

    await tester.enterText(find.byType(TextFormField).first, 'Groceries');
    await tester.enterText(
      find.byType(TextFormField).last,
      'Milk, eggs, and bread',
    );
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Milk, eggs, and bread'), findsOneWidget);
  });
}
